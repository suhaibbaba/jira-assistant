import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class DeskDot extends StatelessWidget {
  final Color color;
  final double? size;
  const DeskDot(this.color, {super.key, this.size});

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size ?? DeskTheme.of(context).dotSize,
        child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      );
}

/// The look of a checkbox; what holds it reacts to clicks.
class DeskCheckbox extends StatelessWidget {
  final bool checked;
  const DeskCheckbox(this.checked, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Container(
      width: t.checkboxSize,
      height: t.checkboxSize,
      decoration: BoxDecoration(
        borderRadius: t.checkboxRadius,
        color: checked ? t.accent : null,
        border: checked ? null : Border.all(color: t.checkBorder),
      ),
      child: checked
          ? Icon(Icons.check, size: t.pillChevron, color: t.onAccent)
          : null,
    );
  }
}

/// A person's initials on a circle, or an outline when there is no one.
class DeskAvatar extends StatelessWidget {
  final String? name;
  final double size;
  const DeskAvatar({super.key, required this.name, required this.size});

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final ends = parts.length == 1 ? parts : [parts.first, parts.last];
    return ends
        .where((p) => p.isNotEmpty)
        .map((p) => p.characters.first)
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final person = name;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: person == null ? t.controlFill : t.avatar,
          shape: BoxShape.circle),
      child: person == null
          ? Icon(Icons.person_outline, size: size * 0.7, color: t.textSecondary)
          : ExcludeSemantics(
              child: Text(initials(person), style: t.avatarText(size))),
    );
  }
}

/// The pull request symbol, which Material's icons lack. Takes its size and
/// color from the [IconTheme], like an [Icon].
class PullRequestIcon extends StatelessWidget {
  final double? size;
  final Color? color;
  const PullRequestIcon({super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? theme.size!),
      painter: _PullRequestPainter(color ?? theme.color!),
    );
  }
}

class _PullRequestPainter extends CustomPainter {
  final Color color;
  const _PullRequestPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Drawn on a 16 by 16 grid.
    canvas
      ..scale(size.width / 16)
      ..drawCircle(const Offset(4, 3.5), 1.9, pen)
      ..drawCircle(const Offset(4, 12.5), 1.9, pen)
      ..drawCircle(const Offset(12, 12.5), 1.9, pen)
      ..drawLine(const Offset(4, 5.4), const Offset(4, 10.6), pen)
      ..drawPath(
          Path()
            ..moveTo(12, 10.6)
            ..lineTo(12, 5.5)
            ..quadraticBezierTo(12, 3.5, 10, 3.5)
            ..lineTo(7.8, 3.5)
            ..moveTo(9.6, 1.7)
            ..lineTo(7.8, 3.5)
            ..lineTo(9.6, 5.3),
          pen);
  }

  @override
  bool shouldRepaint(_PullRequestPainter old) => old.color != color;
}
