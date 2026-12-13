import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../domains/diary/diary.dart';
import '../../../../domains/post/timeline_post.dart';
import '../../../../infrastructures/repositories/app_review_repository.dart';
import '../../../../infrastructures/repositories/diary_repository.dart';
import '../../../../infrastructures/repositories/post_repository.dart';
import '../../../../usecases/save_diary_usecase.dart';
import '../../../providers/diary_reminder_notifier.dart';
import '../../../providers/profile_notifier.dart';

part '_generated/diary_editor_page_controller.freezed.dart';
part '_generated/diary_editor_page_controller.g.dart';

/// 日記を書くページに出す内容。
@freezed
abstract class DiaryEditorPageState with _$DiaryEditorPageState {
  const factory DiaryEditorPageState({
    /// その日にもう書いた自分の日記。日記帳の id ごと。
    required Map<String, Diary> diaries,

    /// その日の自分の記録。古い順。
    required List<TimelinePost> posts,
  }) = _DiaryEditorPageState;
}

/// 日記を書くページで、自分の [date] の日記と記録を読み、日記を書く。
@riverpod
class DiaryEditorPageController extends _$DiaryEditorPageController {
  @override
  Future<DiaryEditorPageState> build(DateTime date) async {
    final myId = (await ref.read(profileProvider.future))?.id;
    final (diaries, posts) = await (
      ref.read(diaryRepositoryProvider).fetchMineOn(date),
      ref.read(postRepositoryProvider).fetchByAuthorsOn([?myId], date),
    ).wait;
    return DiaryEditorPageState(diaries: diaries, posts: posts);
  }

  /// 読み直す。読み直している間も、今の内容を出したままにする。
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // 失敗したことは状態に入り、画面に出る。
    }
  }

  /// [diaryBookIds] の日記帳に、自分の日記として同じ内容を書く。書けたら true。
  /// 写真は、[newPhoto] があればその写真、なければ [photoPath] の写真（今の写真のまま）を付ける。
  /// どちらも null なら写真を外す。
  Future<bool> save({
    required List<String> diaryBookIds,
    required String title,
    required String body,
    String? photoPath,
    Uint8List? newPhoto,
  }) async {
    try {
      await ref.read(saveDiaryUseCaseProvider)(
        diaryBookIds: diaryBookIds,
        date: date,
        title: title,
        body: body,
        photoPath: photoPath,
        newPhoto: newPhoto,
      );
      // 今日の日記を書いたら、今日のリマインダーを出さないようにする。
      ref.read(diaryReminderProvider.notifier).sync();
      // ページを閉じるのを待たせないよう、待たない。レビューを頼めなくても、書けたことは変わらない。
      unawaited(
        ref
            .read(appReviewRepositoryProvider)
            .countDiaryWritten()
            .catchError((Object error) {
              debugPrint('レビューを頼めませんでした: $error');
            }),
      );
      return true;
    } catch (error, stackTrace) {
      debugPrint('日記を書けませんでした: $error\n$stackTrace');
      return false;
    }
  }
}
