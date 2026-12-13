import 'package:in_app_review/in_app_review.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part '_generated/in_app_review_datasource.g.dart';

@riverpod
InAppReviewDatasource inAppReviewDatasource(Ref ref) {
  return InAppReviewDatasource(InAppReview.instance);
}

/// OS のレビューのシート（App Store の星をつけるシート）を出す。
class InAppReviewDatasource {
  const InAppReviewDatasource(this._inAppReview);

  final InAppReview _inAppReview;

  /// レビューのシートを出すよう OS に頼む。
  /// 出すかどうかは OS が決める（iOS では1年に3回まで）ので、出なくても何も返らない。
  /// この端末で出せないときは何もしない。
  Future<void> request() async {
    if (!await _inAppReview.isAvailable()) return;
    await _inAppReview.requestReview();
  }
}
