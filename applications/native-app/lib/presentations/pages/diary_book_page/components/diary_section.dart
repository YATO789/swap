import 'package:flutter/material.dart';

import '../../../../domains/diary/diary.dart';
import '../../../../l10n/l10n.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/format.dart';
import '../../../components/diary_photo.dart';
import '../../../components/reactions.dart';
import '../../../components/user_avatar.dart';

/// 日記のカードの内側の余白。
const _cardPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 14);

/// 日記のカードどうしのあいだ。
const double _cardGap = 10;

/// タイムラインの上に出す、その日の日記のまとまり。
/// 自分の日記を先頭に、メンバーの日記を書いた時刻の新しい順に並べる。
/// 日記を書く入口は下の書き込みバーのペンと、伏せてある日記のカードにある。
class DiarySection extends StatelessWidget {
  const DiarySection({
    super.key,
    required this.diaries,
    required this.myId,
    required this.nameOf,
    required this.avatarUrlOf,
    required this.onOpen,
    required this.onWrite,
    required this.onLongPressMine,
  });

  /// その日の日記。書いた時刻の新しい順。
  final List<Diary> diaries;
  final String? myId;

  /// 書いた人の表示名。
  final String Function(String userId) nameOf;

  /// 書いた人のアイコンの色。
  final String? Function(String userId) avatarUrlOf;

  /// 読める日記を押したとき。
  final ValueChanged<Diary> onOpen;

  /// 伏せてある日記を押したとき。その日の自分の日記を書く。
  final ValueChanged<Diary> onWrite;

  /// 自分の日記を長押ししたとき。編集や削除のメニューを出す。
  final ValueChanged<Diary> onLongPressMine;

  @override
  Widget build(BuildContext context) {
    final mine = diaries.where((diary) => diary.authorId == myId).firstOrNull;
    final others = diaries.where((diary) => diary.authorId != myId);
    final today = diaryToday();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mine != null)
          _DiaryCard(
            diary: mine,
            name: nameOf(mine.authorId),
            avatarUrl: avatarUrlOf(mine.authorId),
            myId: myId,
            nameOf: nameOf,
            avatarUrlOf: avatarUrlOf,
            onTap: () => onOpen(mine),
            onLongPress: () => onLongPressMine(mine),
          ),
        for (final diary in others)
          diary.isLocked
              ? _LockedDiaryCard(
                  diary: diary,
                  name: nameOf(diary.authorId),
                  avatarUrl: avatarUrlOf(diary.authorId),
                  today: today,
                  // この日記帳に書けば読めるようになるので、そのまま日記を開く。
                  // 書けない古い日はもう読めないので、何もしない。
                  onTap: isEditableDiaryDate(diary.date, today: today)
                      ? () => onWrite(diary)
                      : null,
                )
              : _DiaryCard(
                  diary: diary,
                  name: nameOf(diary.authorId),
                  avatarUrl: avatarUrlOf(diary.authorId),
                  myId: myId,
                  nameOf: nameOf,
                  avatarUrlOf: avatarUrlOf,
                  onTap: () => onOpen(diary),
                ),
      ],
    );
  }
}

/// 日記の冒頭を表示するカード。タップで全文を開く。
/// 付いたリアクションはカードの下に並べて見せるだけ。付けるのは開いた日記のページから。
class _DiaryCard extends StatelessWidget {
  const _DiaryCard({
    required this.diary,
    required this.name,
    required this.avatarUrl,
    required this.myId,
    required this.nameOf,
    required this.avatarUrlOf,
    required this.onTap,
    this.onLongPress,
  });

  final Diary diary;
  final String name;
  final String? avatarUrl;
  final String? myId;
  final String Function(String userId) nameOf;
  final String? Function(String userId) avatarUrlOf;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = diary.body ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: _cardGap),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        // 右端に敷いた写真の角を、カードの丸みで切り取る。
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(16),
          child: _CardBody(
            diary: diary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardHeader(
                  name: name,
                  avatarUrl: avatarUrl,
                  writtenAt: diary.writtenAt,
                ),
                const SizedBox(height: 6),
                // 冒頭だけ見せて、続きはタップした詳細で読む。
                _DiaryTitle(title: diary.title),
                // 本文は1行だけ。本文がなくても1行ぶんの高さを取り、カードの高さを揃える。
                const SizedBox(height: 4),
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: colors.textSecondary,
                  ),
                ),
                if (diary.reactions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  // チップは押せない。押すとカードと同じく日記を開く。
                  ReactionChips(
                    reactions: diary.reactions,
                    myId: myId,
                    nameOf: nameOf,
                    avatarUrlOf: avatarUrlOf,
                    filled: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// まだ読めない日記。誰の日記かとタイトルだけを出し、本文は伏せる。
/// タップすると、読めるようにするための日記の画面を開く。
/// [onTap] が null なら、その日の日記はもう書けないので読めないことだけを伝える。
class _LockedDiaryCard extends StatelessWidget {
  const _LockedDiaryCard({
    required this.diary,
    required this.name,
    required this.avatarUrl,
    required this.today,
    required this.onTap,
  });

  final Diary diary;
  final String name;
  final String? avatarUrl;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final canWrite = onTap != null;
    final hint = !canWrite
        ? context.l10n.diarySectionLockedPast
        : diary.date == today
        ? context.l10n.diarySectionLockedToday
        : context.l10n.diarySectionLockedYesterday;
    // カードに出す、読めるようにする方法。写真で幅が狭くなっても1行に収まる長さにする。
    final action = !canWrite
        ? context.l10n.diarySectionLockedPastShort
        : diary.date == today
        ? context.l10n.diarySectionLockedTodayAction
        : context.l10n.diarySectionLockedYesterdayAction;

    return Padding(
      padding: const EdgeInsets.only(bottom: _cardGap),
      child: Semantics(
        button: canWrite,
        label: context.l10n.diarySectionLockedSemantics(
          name,
          formatTime(diary.writtenAt),
          diary.title.isNotEmpty
              ? diary.title
              : context.l10n.diarySectionUntitled,
          hint,
        ),
        excludeSemantics: true,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: colors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          // 右端に敷いた写真の角を、カードの丸みで切り取る。
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            // 写真はタイトルと同じくメンバー全員に見せるので、伏せてある日記でも出す。
            child: _CardBody(
              diary: diary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardHeader(
                    name: name,
                    avatarUrl: avatarUrl,
                    writtenAt: diary.writtenAt,
                  ),
                  const SizedBox(height: 6),
                  // タイトルは続きを読みたくなる予告として見せる。
                  _DiaryTitle(title: diary.title),
                  // 本文の1行目の場所に、読めるようにする方法を短く出す。
                  // 写真で幅が狭くなっても切れないよう、説明と操作を1つの短い文にまとめる。
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // 鍵は上の細い輪より下の四角が目立つので、16 だと文字より下に下がって見える。
                      // 文字（13）と高さが揃って見える 14 にする。
                      Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          action,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      if (canWrite)
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// カードの右端に敷く写真の幅。
const double _photoWidth = 72;

/// 写真と文字のあいだ。
const double _photoGap = 14;

/// カードの中身。内側の余白をあけて [child] を置く。
/// 日記に写真があれば、カードの右端を余白なしで縦長の写真にする。
/// 文字の左端は写真のないカードと同じなので、アイコンと名前の位置がそろう。
/// 写真の高さはカードに合わせるので、写真があってもなくてもカードの高さは変わらない。
class _CardBody extends StatelessWidget {
  const _CardBody({required this.diary, required this.child});

  final Diary diary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final photoPath = diary.photoPath;
    if (photoPath == null) {
      return Padding(padding: _cardPadding, child: child);
    }
    // カードの高さは文字の側で決め、写真はその高さいっぱいに広げる。
    return Stack(
      children: [
        Padding(
          padding: _cardPadding.copyWith(right: _photoWidth + _photoGap),
          child: child,
        ),
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          width: _photoWidth,
          child: DiaryPhoto(
            url: diary.photoUrl,
            cacheKey: photoPath,
            borderRadius: 0,
          ),
        ),
      ],
    );
  }
}

/// カード上部の「（アイコン） 名前 時刻」の行。名前を太字にして、誰の日記かを先に読ませる。
class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.name,
    required this.avatarUrl,
    required this.writtenAt,
  });

  final String name;
  final String? avatarUrl;

  /// 日記を書いた時刻。
  final DateTime writtenAt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserAvatar(imageUrl: avatarUrl, size: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          formatTime(writtenAt),
          style: TextStyle(
            fontSize: 14,
            color: context.appColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// カードの日記のタイトル。1行に収める。
/// タイトルがなければ「タイトルなし」を灰色で出して見た目を揃える。
class _DiaryTitle extends StatelessWidget {
  const _DiaryTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.isNotEmpty ? title : context.l10n.diarySectionUntitled,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: title.isNotEmpty ? null : context.appColors.disabled,
      ),
    );
  }
}
