import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 18)),
      child: Text(label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Anything clickable in the main window: tells [builder] when to look
/// hovered, and draws a ring around the control the keyboard is on.
class DeskPressable extends StatefulWidget {
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  /// Space that reacts to clicks but is outside the visible shape.
  final EdgeInsets hitPadding;
  final Widget Function(BuildContext context, bool hovered) builder;

  const DeskPressable({
    super.key,
    required this.onTap,
    required this.borderRadius,
    required this.builder,
    this.hitPadding = EdgeInsets.zero,
  });

  @override
  State<DeskPressable> createState() => _DeskPressableState();
}

class _DeskPressableState extends State<DeskPressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final ring = _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return InkWell(
      onTap: widget.onTap,
      onHover: (v) => setState(() => _hovered = v),
      onFocusChange: (v) => setState(() => _focused = v),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: Padding(
        padding: widget.hitPadding,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            border: ring ? Border.all(color: t.accent, width: 2) : null,
          ),
          child: widget.builder(context, _hovered && widget.onTap != null),
        ),
      ),
    );
  }
}

enum DeskButtonStyle { plain, primary, claude }

/// A pill-shaped button with a label.
class DeskButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final DeskButtonStyle style;

  const DeskButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.style = DeskButtonStyle.plain,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final (text, fill, hover) = switch (style) {
      DeskButtonStyle.plain => (t.textPrimary, t.controlFill, t.keyFill),
      DeskButtonStyle.primary => (t.onAccent, t.accent, t.accentHover),
      DeskButtonStyle.claude => (t.claudeText, t.claudeFill, t.claudeHover),
    };
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: t.roundRadius,
        builder: (context, hovered) => Container(
          height: t.controlHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: hovered ? hover : fill, borderRadius: t.roundRadius),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: t.smallIcon, color: text),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.button.copyWith(color: text)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round button with only an icon. [tooltip] also names it for screen
/// readers.
class DeskIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double? size;
  final double? iconSize;
  final Color? color;
  final Color? fill;
  final Color? hoverFill;

  const DeskIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size,
    this.iconSize,
    this.color,
    this.fill,
    this.hoverFill,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final side = size ?? t.toolButtonSize;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        child: DeskPressable(
          onTap: onTap,
          borderRadius: t.roundRadius,
          builder: (context, hovered) => Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
                color: hovered ? hoverFill ?? t.controlFill : fill,
                shape: BoxShape.circle),
            child: Icon(icon,
                size: iconSize ?? t.toolIcon, color: color ?? t.toolbarIcon),
          ),
        ),
      ),
    );
  }
}
