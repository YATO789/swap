import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../theme/app_theme.dart';
import '../../../components/pencil_sketch.dart';
import '../../../components/post_button.dart';

/// ホームの書き込みバー（PostButton）に重ねる、鉛筆で書き込んだような説明。
/// ペンを丸で囲んで「日記はここ！」、入力欄の上に「いまをひとことシェア」と書いて矢印で指す。
/// バーと同じ大きさに置き、はみ出してバーの上の余白に描く。タップは下に通す。
/// 日本語の文言を変えたら assets/fonts/Yomogi-Hint.ttf も作り直す（pencil_sketch.dart）。
class PostHint extends StatelessWidget {
  const PostHint({super.key, required this.visible});

  /// 説明を出すか。
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.textPrimary;
    final l10n = context.l10n;

    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              CustomPaint(painter: _PostHintPainter(l10n.postHintShare, color)),
              CustomPaint(
                painter: _DiaryHintPainter(l10n.postHintDiary, color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 入力欄の上に「いまをひとことシェア」と書き、その右端から入力欄へ矢印を下ろす。
class _PostHintPainter extends CustomPainter {
  const _PostHintPainter(this.text, this.color);

  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final input = postButtonInputRect(size);

    final width = drawPencilText(
      canvas,
      text,
      input.topLeft + const Offset(18, -26),
      color,
      fontSize: 16,
    );

    // 矢印は、日本語の文言（16 の大きさで 10 文字、幅 160）の右に合わせて描いてあるので、
    // 文字の幅が違う分だけ左右にずらす。
    final shift = width - 160;
    Offset p(double dx, double dy) {
      return input.topLeft + Offset(dx + shift, dy);
    }

    // 文字の右から少しふくらませて、入力欄の上の縁へ下ろす。
    final control = p(213, -20);
    final tip = p(208, -3);
    final shaft = Path()
      ..moveTo(p(184, -33).dx, p(184, -33).dy)
      ..cubicTo(
        p(204, -37).dx,
        p(204, -37).dy,
        control.dx,
        control.dy,
        tip.dx,
        tip.dy,
      );
    drawPencilLine(canvas, shaft, color);

    // 矢じり。線の向きから左右に開いた短い線を引く。
    final direction = (tip - control).direction;
    final head = Path();
    for (final spread in const [-0.5, 0.5]) {
      final back = Offset.fromDirection(direction + math.pi + spread, 8);
      head
        ..moveTo(tip.dx + back.dx, tip.dy + back.dy)
        ..lineTo(tip.dx, tip.dy);
    }
    drawPencilLine(canvas, head, color);
  }

  @override
  bool shouldRepaint(_PostHintPainter oldDelegate) {
    return text != oldDelegate.text || color != oldDelegate.color;
  }
}

/// ペンをぐるっと丸で囲み、左上に「日記はここ！」と書いて線でつなぐ。
class _DiaryHintPainter extends CustomPainter {
  const _DiaryHintPainter(this.text, this.color);

  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lineEnd = drawPencilCircleAround(
      canvas,
      postButtonPenRect(size).center,
      color,
    );

    // 日本語の文言（18 の大きさで 6 文字、幅 108）の真ん中に、文字の真ん中を合わせる。
    const angle = -5 * math.pi / 180;
    drawPencilText(
      canvas,
      text,
      lineEnd + const Offset(-64, -9) * 0.95 + Offset.fromDirection(angle, 54),
      color,
      fontSize: 18,
      angle: angle,
      align: 0.5,
    );
  }

  @override
  bool shouldRepaint(_DiaryHintPainter oldDelegate) {
    return text != oldDelegate.text || color != oldDelegate.color;
  }
}
