import 'package:flutter_test/flutter_test.dart';
import 'package:swap/domains/app_review/review_milestone.dart';

void main() {
  test('5回目に頼み、そのあとは倍になるごとに頼む', () {
    final milestones = [
      for (var count = 0; count <= 200; count++)
        if (isReviewMilestone(count)) count,
    ];
    expect(milestones, [5, 10, 20, 40, 80, 160]);
  });

  test('次にレビューを頼む回数は、今の回数より大きい最初の回数', () {
    expect(nextReviewMilestone(0), 5);
    expect(nextReviewMilestone(4), 5);
    expect(nextReviewMilestone(5), 10);
    expect(nextReviewMilestone(19), 20);
    expect(nextReviewMilestone(20), 40);
  });
}
