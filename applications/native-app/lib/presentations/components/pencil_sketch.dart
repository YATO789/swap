import 'package:flutter/material.dart';

// 書き込みバー（PostButton）に重ねる、鉛筆で書き込んだような説明を描く道具。
// 文字は Yomogi を、日本語の文言の文字と ASCII だけに絞って入れているので、
// 手書きで出す日本語の文言を変えたら assets/fonts/Yomogi-Hint.ttf も作り直す。

/// 鉛筆で引いた線。少しずらして2回なぞり、濃さにむらを出す。
/// 文字より目立たないよう、文字より薄く引く。
void drawPencilLine(Canvas canvas, Path path, Color color) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawPath(
    path,
    paint
      ..color = color.withValues(alpha: 0.33)
      ..strokeWidth = 1.7,
  );
  canvas.drawPath(
    path.shift(const Offset(0.6, 0.4)),
    paint
      ..color = color.withValues(alpha: 0.24)
      ..strokeWidth = 1.1,
  );
}

/// 鉛筆で書いた文字。[baseline] の位置を左下にして、[angle] だけ傾けて書く。
/// [align] が 0.5 なら [baseline] を下辺の真ん中に、1 なら右下にする。書いた文字の幅を返す。
double drawPencilText(
  Canvas canvas,
  String text,
  Offset baseline,
  Color color, {
  required double fontSize,
  double angle = 0,
  double align = 0,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'YomogiHint',
        fontSize: fontSize,
        color: color.withValues(alpha: 0.72),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final ascent = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  final width = painter.width;
  canvas
    ..save()
    ..translate(baseline.dx, baseline.dy)
    ..rotate(angle);
  painter.paint(canvas, Offset(-width * align, -ascent));
  canvas.restore();
  painter.dispose();
  return width;
}

/// [points] の最初の点から、続く3点ずつで3次ベジェ曲線をつないだ線。
Path pencilCurve(List<Offset> points) {
  final path = Path()..moveTo(points[0].dx, points[0].dy);
  for (var i = 1; i < points.length; i += 3) {
    path.cubicTo(
      points[i].dx,
      points[i].dy,
      points[i + 1].dx,
      points[i + 1].dy,
      points[i + 2].dx,
      points[i + 2].dy,
    );
  }
  return path;
}

/// [center] にあるペンのボタンを一筆でぐるっと囲む丸と、その左上から伸ばす短い線を引く。
/// 線の先（説明の文字を置くあたり）の位置を返す。
Offset drawPencilCircleAround(Canvas canvas, Offset center, Color color) {
  // ペンの中心からの位置。一筆で囲み、書き終わりを少し重ねる。
  Offset p(double dx, double dy) {
    return center + Offset(dx, dy) * 0.95;
  }

  final circle = pencilCurve([
    p(29, -11),
    p(39, 14),
    p(20, 39),
    p(-1, 37),
    // 左上はボタンの角に近いので、角にかからないよう外へふくらませる。
    p(-30, 33),
    p(-36, 6),
    p(-29, -17),
    p(-24, -38),
    p(22, -36),
    p(34, -14),
    p(37, -7),
    p(36, -2),
    p(33, 3),
  ]);
  drawPencilLine(canvas, circle, color);

  final line = pencilCurve([p(-16, -51), p(-10, -45), p(-6, -40), p(-4, -34)]);
  drawPencilLine(canvas, line, color);
  return p(-16, -51);
}
