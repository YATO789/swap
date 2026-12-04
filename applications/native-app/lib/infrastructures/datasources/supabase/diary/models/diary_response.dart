import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:swap/utils/local_date_time_converter.dart';

part '_generated/diary_response.freezed.dart';
part '_generated/diary_response.g.dart';

/// diaries の1行（タイトルと本文を含む）に、リアクションを付けたもの。
@freezed
abstract class DiaryResponse with _$DiaryResponse {
  const factory DiaryResponse({
    required String id,
    required String diaryBookId,
    required String authorId,
    required DateTime date,
    @LocalDateTimeConverter() required DateTime writtenAt,

    /// 空ならタイトルなし。
    required String title,

    required String body,

    /// 写真の R2 の中のパス。写真がなければ null。
    String? photoPath,

    /// 付いたリアクション。
    @Default([]) List<DiaryReactionResponse> diaryReactions,
  }) = _DiaryResponse;

  factory DiaryResponse.fromJson(Map<String, dynamic> json) =>
      _$DiaryResponseFromJson(json);
}

/// diary_reactions の1行。
@freezed
abstract class DiaryReactionResponse with _$DiaryReactionResponse {
  const factory DiaryReactionResponse({
    required String userId,
    required String emoji,
    @LocalDateTimeConverter() required DateTime createdAt,
  }) = _DiaryReactionResponse;

  factory DiaryReactionResponse.fromJson(Map<String, dynamic> json) =>
      _$DiaryReactionResponseFromJson(json);
}
