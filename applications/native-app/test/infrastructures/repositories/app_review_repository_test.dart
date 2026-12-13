import 'package:flutter_test/flutter_test.dart';
import 'package:swap/infrastructures/datasources/platform/in_app_review_datasource.dart';
import 'package:swap/infrastructures/repositories/app_review_repository.dart';

import '../../helpers/fake_stores.dart';

/// レビューのシートを出さず、頼まれた回数を数える。
class _FakeInAppReviewDatasource implements InAppReviewDatasource {
  int requested = 0;

  @override
  Future<void> request() async {
    requested++;
  }
}

void main() {
  test('書いた回数を端末に数え、5・10・20回目にレビューを頼む', () async {
    final store = FakePreferencesStore();
    final inAppReview = _FakeInAppReviewDatasource();
    final repository = AppReviewRepository(inAppReview, store);

    final requestedAt = <int>[];
    for (var i = 0; i < 30; i++) {
      final before = inAppReview.requested;
      await repository.countDiaryWritten();
      if (inAppReview.requested > before) {
        requestedAt.add(store.diaryWrittenCount);
      }
    }

    expect(store.diaryWrittenCount, 30);
    expect(requestedAt, [5, 10, 20]);
  });

  test('前に数えた回数の続きから数える', () async {
    final store = FakePreferencesStore(diaryWrittenCount: 39);
    final inAppReview = _FakeInAppReviewDatasource();

    await AppReviewRepository(inAppReview, store).countDiaryWritten();

    expect(store.diaryWrittenCount, 40);
    expect(inAppReview.requested, 1);
  });
}
