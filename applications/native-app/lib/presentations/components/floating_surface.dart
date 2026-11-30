import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 画面の上に浮かせるボタンの台。紙と同じ色の丸（横に長ければ両端が丸い形）に、
/// 細い枠線と柔らかい影を付けて、下を流れる文字から浮いて見せる。
class FloatingSurface extends StatelessWidget {
  const FloatingSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        shape: StadiumBorder(side: BorderSide(color: colors.border)),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// [FloatingSurface] に載せた丸いアイコンのボタン。
class FloatingIconButton extends StatelessWidget {
  const FloatingIconButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.icon,
  });

  final VoidCallback? onPressed;
  final String tooltip;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return FloatingSurface(
      child: FloatingSurfaceIcon(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: icon,
      ),
    );
  }
}

/// [FloatingSurface] の中に並べるアイコン。いくつか並べて1つの台にまとめるときに使う。
/// [onPressed] が null なら押せない色で出す。
class FloatingSurfaceIcon extends StatelessWidget {
  const FloatingSurfaceIcon({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.icon,
  });

  final VoidCallback? onPressed;
  final String tooltip;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size(floatingButtonSize, floatingButtonSize),
        foregroundColor: colors.textPrimary,
        disabledForegroundColor: colors.disabled,
      ),
      icon: icon,
    );
  }
}

/// [FloatingSurface] に載せた、「保存」や「送る」などの文字のボタン。
/// [busy] の間は押せないようにして、文字の代わりにくるくるを出す。
/// [onPressed] が null なら押せない色で出す。
class FloatingTextButton extends StatelessWidget {
  const FloatingTextButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return FloatingSurface(
      child: FloatingSurfaceText(
        onPressed: onPressed,
        label: label,
        busy: busy,
      ),
    );
  }
}

/// [FloatingSurface] の中に並べる文字のボタン。アイコンと並べて1つの台にまとめるときに使う。
/// [busy] の間は押せないようにして、文字の代わりにくるくるを出す。
class FloatingSurfaceText extends StatelessWidget {
  const FloatingSurfaceText({
    super.key,
    required this.onPressed,
    required this.label,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return TextButton(
      onPressed: busy ? null : onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(floatingButtonSize, floatingButtonSize),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        foregroundColor: colors.textPrimary,
        disabledForegroundColor: colors.disabled,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.textSecondary,
              ),
            )
          : Text(label),
    );
  }
}

/// 浮かせるボタンの高さ。
const floatingButtonSize = 48.0;
