import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../../domains/diary/diary.dart';
import '../../../../domains/diary_book/diary_book_member.dart';
import '../../../../domains/post/timeline_post.dart';
import '../../../../l10n/l10n.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/format.dart';
import '../../../components/dismissible_selectable_text.dart';
import '../../../components/track_view.dart';
import '../../../components/user_avatar.dart';
import 'diary_section.dart';
import 'post_responder.dart';
import '../../../components/reactions.dart';

/// その日の日記と、時間帯ごとの記録を表示するタイムライン。
/// 自分の記録は下の書き込みバーから書くので、ここには自分の書き込み欄を置かない。
/// 上下に浮かせたボタンの下までのばして置き、最初と最後はボタンに隠れないようあける。
class TimelineView extends HookWidget {
  const TimelineView({
    super.key,
    required this.heading,
    required this.diaryBookId,
    required this.date,
    required this.myId,
    required this.members,
    required this.diaries,
    required this.posts,
    required this.onRefresh,
    required this.onOpenDiary,
    required this.onLongPressMyDiary,
    required this.onDeletePost,
    required this.onReact,
  });

  /// いちばん上に置く見出し。上に浮かせたボタンの高さぶんを自分で占め、記録と一緒にスクロールする。
  final Widget heading;

  final String diaryBookId;
  final DateTime date;
  final String? myId;
  final List<DiaryBookMember> members;

  /// その日の日記。書いた時刻の新しい順。
  final List<Diary> diaries;

  /// その日の記録。古い順。
  final List<TimelinePost> posts;

  /// 引っ張って読み直したとき。
  final Future<void> Function() onRefresh;
  final ValueChanged<Diary> onOpenDiary;

  /// 自分の日記を長押ししたとき。
  final ValueChanged<Diary> onLongPressMyDiary;

  /// 自分の記録を長押ししたとき。
  final ValueChanged<TimelinePost> onDeletePost;

  /// ほかの人の記録に、自分のリアクションを絵文字で付けたとき。同じ絵文字なら取り消す。
  final void Function(TimelinePost post, String emoji) onReact;

  @override
  Widget build(BuildContext context) {
    // 今日のページかを決める現在時刻。日付は0時に変わるので、正時ごとに更新する。
    final now = useState(DateTime.now());
    useEffect(() {
      Timer? timer;
      void scheduleNextHour() {
        final current = DateTime.now();
        final nextHour = DateTime(
          current.year,
          current.month,
          current.day,
          current.hour + 1,
        );
        timer = Timer(nextHour.difference(current), () {
          now.value = DateTime.now();
          scheduleNextHour();
        });
      }

      scheduleNextHour();
      return () => timer?.cancel();
    }, const []);

    final membersById = {for (final member in members) member.userId: member};
    // 日記帳を抜けた人の名前は読めない。
    String nameOf(String userId) =>
        membersById[userId]?.displayName ?? context.l10n.commonFormerMember;
    String? avatarUrlOf(String userId) => membersById[userId]?.avatarUrl;

    // 新しい時間帯が上に来るように逆順で表示する。
    final hours = _groupByHour(posts).reversed.toList();
    final isToday = date == diaryDateOf(now.value);
    final insets = MediaQuery.paddingOf(context);
    final bottomPadding = 24 + insets.bottom;

    return RefreshIndicator(
      onRefresh: onRefresh,
      // 読み直しの印は、上に浮かせたボタンの下から出す。
      edgeOffset: insets.top,
      child: CustomScrollView(
        // 記録が少なくても引っ張って読み直せるようにする。
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: heading),
          // 日記があれば記録の上に出す。なければ何も出さない。
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            sliver: SliverToBoxAdapter(
              child: DiarySection(
                diaries: diaries,
                myId: myId,
                nameOf: nameOf,
                avatarUrlOf: avatarUrlOf,
                onOpen: onOpenDiary,
                onLongPressMine: onLongPressMyDiary,
              ),
            ),
          ),
          // 今日より前で、記録はないが日記はある日は、日記だけを見せて案内は出さない。
          if (hours.isEmpty && !isToday && diaries.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
            )
          else if (hours.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 40, 24, bottomPadding),
              // 今日は白紙のページとして出し、画面が寂しくならないようにする。
              sliver: SliverToBoxAdapter(
                child: isToday ? const _BlankPage() : const _EmptyPosts(),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, bottomPadding),
              sliver: SliverList.separated(
                itemCount: hours.length,
                itemBuilder: (context, index) => _HourSection(
                  diaryBookId: diaryBookId,
                  date: date,
                  hour: hours[index],
                  myId: myId,
                  nameOf: nameOf,
                  avatarUrlOf: avatarUrlOf,
                  onDeletePost: onDeletePost,
                  onReact: onReact,
                ),
                separatorBuilder: (context, index) => const Divider(),
              ),
            ),
        ],
      ),
    );
  }
}

/// ある時間帯（何時台か）の記録。
typedef _TimelineHour = ({int hour, List<TimelinePost> posts});

/// 古い順の記録を、時間帯ごとにまとめる。時間帯も古い順。
List<_TimelineHour> _groupByHour(List<TimelinePost> posts) {
  final byHour = <int, List<TimelinePost>>{};
  for (final post in posts) {
    byHour.putIfAbsent(post.postedAt.hour, () => []).add(post);
  }
  return [
    for (final entry in byHour.entries) (hour: entry.key, posts: entry.value),
  ];
}

class _EmptyPosts extends StatelessWidget {
  const _EmptyPosts();

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.textSecondary;

    return Column(
      children: [
        Icon(Icons.schedule_outlined, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          context.l10n.commonNoPostsThisDay,
          style: TextStyle(fontSize: 14, color: color),
        ),
      ],
    );
  }
}

/// 今日まだ誰も記録していないときに出す、白紙のページ。
class _BlankPage extends StatelessWidget {
  const _BlankPage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        Text(
          context.l10n.timelineBlankTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.timelineBlankMessage,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _HourSection extends StatelessWidget {
  const _HourSection({
    required this.diaryBookId,
    required this.date,
    required this.hour,
    required this.myId,
    required this.nameOf,
    required this.avatarUrlOf,
    required this.onDeletePost,
    required this.onReact,
  });

  final String diaryBookId;
  final DateTime date;
  final _TimelineHour hour;
  final String? myId;
  final String Function(String userId) nameOf;
  final String? Function(String userId) avatarUrlOf;
  final ValueChanged<TimelinePost> onDeletePost;
  final void Function(TimelinePost post, String emoji) onReact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HourHeader(hour: hour.hour),
          const SizedBox(height: 10),
          for (final post in hour.posts.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _PostCard(
                diaryBookId: diaryBookId,
                date: date,
                post: post,
                myId: myId,
                nameOf: nameOf,
                avatarUrlOf: avatarUrlOf,
                onDelete: () => onDeletePost(post),
                onReact: (emoji) => onReact(post, emoji),
              ),
            ),
        ],
      ),
    );
  }
}

class _HourHeader extends StatelessWidget {
  const _HourHeader({required this.hour});

  final int hour;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        '${hour.toString().padLeft(2, '0')}:00',
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.diaryBookId,
    required this.date,
    required this.post,
    required this.myId,
    required this.nameOf,
    required this.avatarUrlOf,
    required this.onDelete,
    required this.onReact,
    this.lifted = false,
  });

  /// コメントを読み書きする、日記帳の id とページの日付。
  final String diaryBookId;
  final DateTime date;
  final TimelinePost post;
  final String? myId;
  final String Function(String userId) nameOf;
  final String? Function(String userId) avatarUrlOf;
  final VoidCallback onDelete;
  final ValueChanged<String> onReact;

  /// 絵文字を選ぶときに浮かせて出す見本か。押せるところを出さない。
  final bool lifted;

  static const _nameStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  /// 名前の行と本文のあいだ。
  static const double _headerGap = 4;

  /// 左に出す、書いた人のアイコンの大きさ。
  static const double _avatarSize = 36;

  /// 本文の左端。アイコンの幅とその右の間隔のぶん。
  static const double _contentIndent = _avatarSize + 12;

  /// リアクションとコメントの画面を開く。自分の記録ではコメントだけにする。
  Future<void> _respond(BuildContext context) async {
    final l10n = context.l10n;
    final canReact = post.authorId != myId;
    final emoji = await showPostResponder(
      context,
      target: context,
      diaryBookId: diaryBookId,
      date: date,
      postId: post.id,
      myId: myId,
      canReact: canReact,
      current: post.reactionOf(myId),
      hintText: canReact
          ? l10n.commentHintTo(nameOf(post.authorId))
          : l10n.commentHintMine,
      nameOf: nameOf,
      avatarUrlOf: avatarUrlOf,
      liftedBuilder: (_) => _PostCard(
        diaryBookId: diaryBookId,
        date: date,
        post: post,
        myId: myId,
        nameOf: nameOf,
        avatarUrlOf: avatarUrlOf,
        onDelete: onDelete,
        onReact: onReact,
        lifted: true,
      ),
    );
    if (emoji == null || !canReact) return;
    onReact(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMine = post.authorId == myId;
    // リアクションは自分の記録には付けない。コメントは自分の記録にも書ける。
    final canReact = !isMine && !lifted;
    // ボタンの中心を、左のアイコンの中心に合わせる。本文が何行あっても動かさない。
    const buttonTop = (_avatarSize - ReactionButton.size) / 2;

    // 自分の記録は長押しで削除できる。
    return InkWell(
      onLongPress: isMine && !lifted ? onDelete : null,
      borderRadius: BorderRadius.circular(12),
      // 記録は枠で囲まず、アイコンの色で誰のものかを見せる。枠は日記のカードだけに付ける。
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 記録が長くても、アイコンは左上に置いたままにする。
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserAvatar(
                  imageUrl: avatarUrlOf(post.authorId),
                  size: _avatarSize,
                ),
                const SizedBox(width: 12),
                Expanded(
                  // 名前・時刻・本文は1つにまとめて読み上げる。リアクションは押せるので分けておく。
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                nameOf(post.authorId),
                                overflow: TextOverflow.ellipsis,
                                style: _nameStyle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              formatTime(post.postedAt),
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: _headerGap),
                        // 本文は長押しからなぞって選び、コピーできるようにする。
                        // 浮かせた見本では選ばせない。
                        if (lifted)
                          Text(
                            post.message,
                            style: const TextStyle(fontSize: 15),
                          )
                        else
                          DismissibleSelectableText(
                            post.message,
                            style: const TextStyle(fontSize: 15),
                          ),
                      ],
                    ),
                  ),
                ),
                if (!lifted)
                  Transform.translate(
                    offset: const Offset(0, buttonTop),
                    child: ReactionButton(
                      current: post.reactionOf(myId),
                      withComments: true,
                      commentCount: post.comments.length,
                      onPressed: () => _respond(context),
                    ),
                  )
                else
                  // 浮かせた見本でも、ボタンの場所は空けて元の並びと揃える。
                  const SizedBox(width: ReactionButton.size),
              ],
            ),
            // 添えた曲とリアクションは、本文と左を揃え、右はリアクションのボタンの右端まで広げる。
            // 曲は名前・時刻・本文とは分けて、再生ボタンを押せるようにする。
            if (post.track case final track?)
              Padding(
                padding: const EdgeInsets.only(left: _contentIndent, top: 8),
                child: TrackCard(track: track, enabled: !lifted),
              ),
            if (post.reactions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: _contentIndent, top: 6),
                child: ReactionChips(
                  reactions: post.reactions,
                  myId: myId,
                  nameOf: nameOf,
                  avatarUrlOf: avatarUrlOf,
                  onTap: canReact ? onReact : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
