import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/glass_surface.dart';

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

/// Anything clickable on the glass screens: tells [builder] when to look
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

enum DeskButtonStyle { glass, primary, claude }

/// A pill-shaped button with a label.
class DeskButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Widget? leading;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final DeskButtonStyle style;

  const DeskButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.style = DeskButtonStyle.glass,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final (text, fill, hover, border, shadow) = switch (style) {
      DeskButtonStyle.glass => (
          t.textPrimary,
          t.buttonFill,
          t.buttonHover,
          t.buttonBorder,
          t.buttonShadow
        ),
      DeskButtonStyle.primary => (
          t.onAccent,
          t.accent,
          t.accentHover,
          Colors.transparent,
          t.primaryShadow
        ),
      DeskButtonStyle.claude => (
          t.claudeText,
          t.claudeFill,
          t.claudeHover,
          t.buttonBorder,
          t.buttonShadow
        ),
    };
    final radius = BorderRadius.circular(t.controlHeight / 2);
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: radius,
        builder: (context, hovered) => OuterShadow(
          shadow: shadow,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: DeskTheme.motion(context),
            constraints: BoxConstraints(minHeight: t.controlHeight),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: hovered ? hover : fill,
              borderRadius: radius,
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 6)],
                if (icon != null) ...[
                  Icon(icon, size: t.iconSize, color: text),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.button.copyWith(color: text)),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 6),
                  Icon(trailingIcon, size: t.iconSize, color: t.textSecondary),
                ],
              ],
            ),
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

  const DeskIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final radius = BorderRadius.circular(t.controlHeight / 2);
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        child: DeskPressable(
          onTap: onTap,
          borderRadius: radius,
          builder: (context, hovered) => OuterShadow(
            shadow: t.buttonShadow,
            borderRadius: radius,
            child: AnimatedContainer(
              duration: DeskTheme.motion(context),
              width: t.controlHeight,
              height: t.controlHeight,
              decoration: BoxDecoration(
                color: hovered ? t.buttonHover : t.buttonFill,
                shape: BoxShape.circle,
                border: Border.all(color: t.buttonBorder),
              ),
              child: Icon(icon, size: t.iconSize, color: t.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
