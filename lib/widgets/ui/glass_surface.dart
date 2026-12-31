import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:triage/theme/desk_theme.dart';

/// The frosted panel behind the top bar, the filters, the cards and the count
/// pills.
class GlassSurface extends StatelessWidget {
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  /// Without it the surface gets a slightly more solid fill instead.
  final bool blur;

  /// Replaces the usual glass color, for example on a warning.
  final Color? fill;
  final Widget child;

  const GlassSurface({
    super.key,
    required this.borderRadius,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.blur = true,
    this.fill,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final clear = t.glassHighlight.withValues(alpha: 0);
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: fill ?? (blur ? t.glassFill : t.cardFill),
        border: Border.all(color: t.glassBorder),
        borderRadius: borderRadius,
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Padding(padding: padding, child: child),
          Positioned(
            top: 1,
            left: borderRadius.topLeft.x,
            right: borderRadius.topRight.x,
            height: 1,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [clear, t.glassHighlight, t.glassHighlight, clear],
                    stops: const [0, 0.1, 0.9, 1],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (blur) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: t.glassBlur, sigmaY: t.glassBlur),
        child: surface,
      );
    }
    return OuterShadow(
      shadow: t.glassShadow,
      borderRadius: borderRadius,
      child: ClipRRect(borderRadius: borderRadius, child: surface),
    );
  }
}

/// A shadow only around its child. [BoxDecoration] also paints it underneath,
/// where it would show through the glass and turn it grey.
class OuterShadow extends StatelessWidget {
  final BoxShadow shadow;
  final BorderRadius borderRadius;
  final Widget child;

  const OuterShadow({
    super.key,
    required this.shadow,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _OuterShadowPainter(shadow, borderRadius),
        child: child,
      );
}

class _OuterShadowPainter extends CustomPainter {
  final BoxShadow shadow;
  final BorderRadius borderRadius;
  const _OuterShadowPainter(this.shadow, this.borderRadius);

  @override
  void paint(Canvas canvas, Size size) {
    final shape = borderRadius.toRRect(Offset.zero & size).scaleRadii();
    final reach = shadow.blurRadius * 2 + shadow.offset.distance;
    canvas
      ..save()
      ..clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(shape.outerRect.inflate(reach))
        ..addRRect(shape))
      ..drawRRect(shape.shift(shadow.offset), shadow.toPaint())
      ..restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) =>
      old.shadow != shadow || old.borderRadius != borderRadius;
}

/// Cuts a scrolling list off at its top and bottom only, so that the shadows
/// of its cards can spread past the sides. The list itself must not clip.
class VerticalClip extends StatelessWidget {
  final Widget child;
  const VerticalClip({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      ClipRect(clipper: const _VerticalClipper(), child: child);
}

class _VerticalClipper extends CustomClipper<Rect> {
  const _VerticalClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, 0, size.width * 2, size.height);

  @override
  bool shouldReclip(_VerticalClipper old) => false;
}

/// The page behind the glass: a pale base with four soft lights.
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: t.pageBase)),
        for (final glow in t.pageGlows)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: glow.center,
                  radius: glow.radius,
                  colors: [glow.color, glow.color.withValues(alpha: 0)],
                  stops: const [0, 0.7],
                ),
              ),
            ),
          ),
        Positioned.fill(child: child),
      ],
    );
  }
}
