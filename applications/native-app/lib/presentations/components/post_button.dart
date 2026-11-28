import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../domains/diary/diary.dart';
import '../../domains/diary_book/diary_book.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../pages/router/router.dart';
import 'floating_surface.dart';
import 'post_sheet/post_sheet.dart';

/// 画面の下に浮かせる書き込みバー。左は「ひとこと」の入力欄風の欄で、
/// 押すと投稿シートを開く。右のペンは日記を書くページを開く。
/// 背景は持たないので、Scaffold の extendBody と合わせて一覧の上に重ね、一覧はこの下をくぐらせる。
/// [diaryBook] を渡すと、記録も日記もその日記帳に入れる前提で開く。
/// どの日記帳に日記を書くかは、書くページで投稿するときに選ぶ。
class PostButton extends StatelessWidget {
  const PostButton({
    super.key,
    this.diaryBook,
    this.diaryDate,
    this.canWriteDiary = true,
    this.canPost = true,
    this.onPosted,
    this.onDiaryClosed,
  });

  final DiaryBook? diaryBook;

  /// ペンで書く日記の日付。null なら今日。
  final DateTime? diaryDate;

  /// ペンで日記を書けるか。false ならペンを消しゴムで消すように消す。
  final bool canWriteDiary;

  /// 「ひとこと」を書けるか。false なら欄を消しゴムで消すように消す。
  final bool canPost;

  /// 記録したときに呼ぶ。表示している記録を読み直すのに使う。
  final VoidCallback? onPosted;

  /// 日記を書くページを閉じたときに呼ぶ。表示している日記を読み直すのに使う。
  final VoidCallback? onDiaryClosed;

  Future<void> _openPostSheet(BuildContext context) async {
    final posted = await showPostSheet(context, diaryBook: diaryBook);
    if (posted) onPosted?.call();
  }

  Future<void> _openDiaryEditor(BuildContext context, DateTime date) async {
    await DiaryEditorRoute(
      date: date,
      diaryBook: diaryBook?.id,
      // 書いた日記を直すのは日記の詳細からなので、ここからは白紙で開く。
      blank: true,
    ).push<void>(context);
    onDiaryClosed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final today = diaryToday();
    final date = diaryDate ?? today;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _barPadding,
          _barTop,
          _barPadding,
          12,
        ),
        // 書けないものは、ひとことの欄はペンのほうへたたみ、ペンは縮めて消す。
        // 消えても場所は空けたままにし、バーの高さとペンの位置は変えない。
        child: SizedBox(
          height: floatingButtonSize,
          child: Row(
            children: [
              Expanded(
                child: _FoldTowardPen(
                  visible: canPost,
                  child: Semantics(
                    button: true,
                    label: l10n.commonPost,
                    excludeSemantics: true,
                    child: FloatingSurface(
                      child: InkWell(
                        onTap: () => _openPostSheet(context),
                        child: Container(
                          height: floatingButtonSize,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.centerLeft,
                          child: _FadeFirst(
                            visible: canPost,
                            child: Text(
                              l10n.commonSaySomething,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                fontSize: 17,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: _barGap),
              _ShrinkAway(
                visible: canWriteDiary,
                child: FloatingIconButton(
                  onPressed: () => _openDiaryEditor(context, date),
                  tooltip: date == today
                      ? l10n.postButtonWriteToday
                      : l10n.postButtonWriteYesterday,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ひとことの欄をたたむのにかける時間。
const _foldDuration = Duration(milliseconds: 300);

/// ペンを縮めて消すのにかける時間。
const _shrinkDuration = Duration(milliseconds: 220);

/// [visible] が false になると 0 から 1 へ、true に戻ると 1 から 0 へ進む値。
/// 端末で動きを減らす設定なら、動かさずにすぐ切り替える。
double _useHideProgress(
  BuildContext context, {
  required bool visible,
  required Duration duration,
  required Curve curve,
  Curve? reverseCurve,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final controller = useAnimationController(
    duration: duration,
    initialValue: visible ? 0 : 1,
  );
  final curved = useMemoized(
    () => CurvedAnimation(
      parent: controller,
      curve: curve,
      reverseCurve: reverseCurve,
    ),
    [controller],
  );
  useEffect(() {
    return curved.dispose;
  }, [curved]);
  useEffect(() {
    if (reduceMotion) {
      controller.value = visible ? 0 : 1;
    } else if (visible) {
      controller.reverse();
    } else {
      controller.forward();
    }
    return null;
  }, [visible, reduceMotion]);
  return useAnimation(curved);
}

/// 消えている、または消えかけている [child] を押せず、読み上げもしないようにする。
Widget _inert({required bool visible, required Widget child}) {
  return ExcludeSemantics(
    excluding: !visible,
    child: IgnorePointer(ignoring: !visible, child: child),
  );
}

/// [visible] が false になったら、[child] の幅を右（ペンのほう）へ向かって縮めて消す。
/// 縮み終わりに近づいたら薄くする。true に戻ったら逆にたどって出す。
/// 消えても与えられた場所は取ったままにする。
class _FoldTowardPen extends HookWidget {
  const _FoldTowardPen({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = _useHideProgress(
      context,
      visible: visible,
      duration: _foldDuration,
      curve: Curves.easeInOut,
    );
    if (progress >= 1) return const SizedBox.shrink();

    // 幅が狭くなってから薄くし、最後に影ごと消えるようにする。
    final opacity = 1 - const Interval(0.5, 1).transform(progress);
    return _inert(
      visible: visible,
      child: Align(
        alignment: Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: 1 - progress,
          child: Opacity(opacity: opacity, child: child),
        ),
      ),
    );
  }
}

/// 欄をたたみ始める前に、中の文字を先に消す。縮むあいだに文字がつぶれて見えないようにする。
class _FadeFirst extends HookWidget {
  const _FadeFirst({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = _useHideProgress(
      context,
      visible: visible,
      duration: _foldDuration,
      curve: const Interval(0, 0.4),
    );
    return Opacity(opacity: 1 - progress, child: child);
  }
}

/// [visible] が false になったら、[child] を真ん中へ縮めて消す。
/// true に戻ったら、少し大きくなってから元の大きさに戻るように出す。
class _ShrinkAway extends HookWidget {
  const _ShrinkAway({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = _useHideProgress(
      context,
      visible: visible,
      duration: _shrinkDuration,
      curve: Curves.easeIn,
      // 戻るときは 1 から 0 へ進むので、0 の手前で一度 0 を下回る曲線にして、少し大きくしてから戻す。
      reverseCurve: Curves.easeInBack,
    );
    return _inert(
      visible: visible,
      child: Opacity(
        opacity: (1 - progress).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: (1 - progress).clamp(0.0, 1.2),
          child: child,
        ),
      ),
    );
  }
}

// 書き込みバーに重ねる説明の位置を合わせるための、バーの中の並び。
// 左右 20、上 8 の余白に、高さ 48 の入力欄と 48 角のペンを 8 あけて並べている。
const _barPadding = 20.0;
const _barTop = 8.0;
const _barGap = 8.0;

/// [size] の大きさの書き込みバーの中で、右のペンのボタンがある場所。
Rect postButtonPenRect(Size size) {
  return Rect.fromLTWH(
    size.width - _barPadding - floatingButtonSize,
    _barTop,
    floatingButtonSize,
    floatingButtonSize,
  );
}

/// [size] の大きさの書き込みバーの中で、左の「ひとこと」の欄がある場所。
Rect postButtonInputRect(Size size) {
  return Rect.fromLTRB(
    _barPadding,
    _barTop,
    size.width - _barPadding - floatingButtonSize - _barGap,
    _barTop + floatingButtonSize,
  );
}
