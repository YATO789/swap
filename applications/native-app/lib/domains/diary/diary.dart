import 'package:freezed_annotation/freezed_annotation.dart';

import '../reaction/reaction.dart';

part '_generated/diary.freezed.dart';

/// 1日の締めくくりに書く日記。日記帳と [date] ごとに1人1つだけ。
@freezed
abstract class Diary with _$Diary {
  const Diary._();

  const factory Diary({
    required String id,
    required String authorId,
    required DateTime date,
    required DateTime writtenAt,
    @Default('') String title,
    @Default('') String body,
    String? photoPath,
    String? photoUrl,
    @Default([]) List<Reaction> reactions,
  }) = _Diary;

  /// [userId] の人が付けた絵文字。付けていなければ null。
  String? reactionOf(String? userId) {
    return reactions.emojiOf(userId);
  }

  /// [userId] の人のリアクションを [emoji] にした日記。同じ絵文字なら取り消す。
  /// 付け替えたときは並びの最後に回す。
  Diary reactedBy(String userId, String emoji) {
    return copyWith(reactions: reactions.reactedBy(userId, emoji));
  }
}

/// 日記のタイトルと本文の最大文字数。DB の diary_contents の制約と合わせる。
const maxDiaryTitleLength = 40;
const maxDiaryBodyLength = 1000;

/// [time] がどの日の日記に当たるか（年月日のみ）を返す。端末の暦の日付そのまま。
DateTime diaryDateOf(DateTime time) {
  return DateTime(time.year, time.month, time.day);
}

/// 今の日記の日付。呼ぶたびに今の時刻から計算する。
DateTime diaryToday() {
  return diaryDateOf(DateTime.now());
}

/// 日記の [date] が始まる時刻（その日の0時）。
DateTime diaryDayStartOf(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

/// 自分の日記を書いたり直したりできる日か。書き忘れや夜更かしに備えて昨日まで。
bool isEditableDiaryDate(DateTime date, {required DateTime today}) {
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  return date == today || date == yesterday;
}
