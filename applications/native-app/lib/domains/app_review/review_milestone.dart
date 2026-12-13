/// 最初にレビューを頼む、日記を書いた回数。
const firstReviewMilestone = 5;

/// 日記を書いた回数が [count] になったときに、レビューを頼むか。
/// 5回目に頼み、そのあとは 10・20・40… と倍になるごとに頼む。
bool isReviewMilestone(int count) {
  if (count < firstReviewMilestone) return false;
  if (count % firstReviewMilestone != 0) return false;
  final times = count ~/ firstReviewMilestone;
  // 2 の累乗（1, 2, 4, 8…）なら、ビットが1つだけ立っている。
  return times & (times - 1) == 0;
}

/// 日記を書いた回数が今 [count] のとき、次にレビューを頼む回数。
int nextReviewMilestone(int count) {
  var milestone = firstReviewMilestone;
  while (milestone <= count) {
    milestone *= 2;
  }
  return milestone;
}
