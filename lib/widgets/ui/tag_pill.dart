import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/app_button.dart';

/// A small tinted label.
class TagPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const TagPill(
      {super.key, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    Widget pill(bool hovered) => Container(
          height: t.pillHeight,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: hovered ? 0.18 : 0.1),
              borderRadius: t.roundRadius),
          child: Center(
            widthFactor: 1,
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.small.copyWith(color: color)),
          ),
        );
    if (onTap == null) return pill(false);
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: t.roundRadius,
        hitPadding: EdgeInsets.symmetric(
            vertical: (t.controlHeight - t.pillHeight) / 2),
        builder: (_, hovered) => pill(hovered),
      ),
    );
  }
}

class AskClaudeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const AskClaudeButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => DeskButton(
        label: label,
        icon: Icons.auto_awesome_outlined,
        style: DeskButtonStyle.claude,
        onTap: onTap,
      );
}
