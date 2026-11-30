import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../theme/app_theme.dart';
import '../../../components/pencil_sketch.dart';
import '../../../components/post_button.dart';

/// 昨日のページを見ているとき、書き込みバー（PostButton）のペンに重ねる鉛筆書きの説明。
/// ペンを丸で囲み、左上に「昨日の日記まで書けるよ！」と書いて線でつなぐ。
/// バーと同じ大きさに置き、はみ出してバーの上の余白に描く。タップは下に通す。
/// 文言を変えたら assets/fonts/Yomogi-Hint.ttf も作り直す（pencil_sketch.dart）。
class YesterdayDiaryHint extends StatelessWidget {
  const YesterdayDiaryHint({super.key, required this.visible});

  /// 説明を出すか。
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: CustomPaint(
            size: Size.infinite,
            painter: _YesterdayDiaryHintPainter(
              context.l10n.diaryBookYesterdayDiaryHint,
              context.appColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _YesterdayDiaryHintPainter extends CustomPainter {
  const _YesterdayDiaryHintPainter(this.text, this.color);

  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lineEnd = drawPencilCircleAround(
      canvas,
      postButtonPenRect(size).center,
      color,
    );

    // 文言が長いので、線の先の上に文字の右端を合わせ、左へ書き出す。
    const angle = -5 * math.pi / 180;
    drawPencilText(
      canvas,
      text,
      lineEnd + const Offset(10, -8),
      color,
      fontSize: 17,
      angle: angle,
      align: 1,
    );
  }

  @override
  bool shouldRepaint(_YesterdayDiaryHintPainter oldDelegate) {
    return text != oldDelegate.text || color != oldDelegate.color;
  }
}
