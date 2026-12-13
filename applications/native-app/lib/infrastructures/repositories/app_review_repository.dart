import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:swap/domains/app_review/review_milestone.dart';
import 'package:swap/infrastructures/datasources/platform/in_app_review_datasource.dart';
import 'package:swap/infrastructures/datasources/stores/preferences_store.dart';

part '_generated/app_review_repository.g.dart';

@riverpod
AppReviewRepository appReviewRepository(Ref ref) {
  return AppReviewRepository(
    ref.watch(inAppReviewDatasourceProvider),
    ref.watch(preferencesStoreProvider),
  );
}

/// 日記を書いた回数を端末に数え、決まった回数になったらレビューを頼む。
class AppReviewRepository {
  const AppReviewRepository(this._inAppReview, this._store);

  final InAppReviewDatasource _inAppReview;
  final PreferencesStore _store;

  /// この端末で日記を書いた回数。
  int get diaryWrittenCount {
    return _store.readDiaryWrittenCount();
  }

  /// 日記を書いた回数を [count] にする。デバッグページで、レビューを頼む回数を試すのに使う。
  Future<void> saveDiaryWrittenCount(int count) {
    return _store.saveDiaryWrittenCount(count);
  }

  /// 日記を書いたことを数える。5・10・20・40…回目なら、レビューのシートを出すよう頼む。
  /// 何冊の日記帳に一度に書いても、書き直しでも、保存1回で1回と数える。
  Future<void> countDiaryWritten() async {
    final count = _store.readDiaryWrittenCount() + 1;
    await _store.saveDiaryWrittenCount(count);
    if (isReviewMilestone(count)) await _inAppReview.request();
  }
}
