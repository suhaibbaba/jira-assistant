import 'package:flutter/widgets.dart';

/// Shadows only around the child. [BoxDecoration] also paints them underneath,
/// where they would show through the glass and turn it grey.
class OuterShadow extends StatelessWidget {
  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;
  final Widget child;

  const OuterShadow({
    super.key,
    required this.shadows,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _OuterShadowPainter(shadows, borderRadius),
        child: child,
      );
}

class _OuterShadowPainter extends CustomPainter {
  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;
  const _OuterShadowPainter(this.shadows, this.borderRadius);

  @override
  void paint(Canvas canvas, Size size) {
    final shape = borderRadius.toRRect(Offset.zero & size).scaleRadii();
    for (final shadow in shadows) {
      final reach =
          shadow.blurRadius * 2 + shadow.spreadRadius + shadow.offset.distance;
      canvas
        ..save()
        ..clipPath(Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(shape.outerRect.inflate(reach))
          ..addRRect(shape))
        ..drawRRect(shape.inflate(shadow.spreadRadius).shift(shadow.offset),
            shadow.toPaint())
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) =>
      old.shadows != shadows || old.borderRadius != borderRadius;
}
