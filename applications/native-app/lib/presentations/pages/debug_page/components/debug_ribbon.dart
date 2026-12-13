import 'package:flutter/material.dart';

/// 画面の右下の角に「DEBUG」のリボンを重ねる。リボンをタップすると [onTap] を呼ぶ。
/// 開発中だけ、アプリ全体を包んで使う。
class DebugRibbon extends StatelessWidget {
  const DebugRibbon({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  /// タップを受ける右下の四角の大きさ。リボンが斜めに横切る範囲を覆う。
  static const _tapAreaSize = 56.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        child,
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: const Banner(
              message: 'DEBUG',
              location: BannerLocation.bottomEnd,
              textDirection: TextDirection.ltr,
              layoutDirection: TextDirection.ltr,
              child: SizedBox.square(dimension: _tapAreaSize),
            ),
          ),
        ),
      ],
    );
  }
}
