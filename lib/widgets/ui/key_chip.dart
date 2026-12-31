import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/app_button.dart';

/// A ticket key that opens the ticket in the browser.
class KeyChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const KeyChip({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final radius = BorderRadius.circular(t.pillHeight / 2);
    return Semantics(
      link: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: radius,
        hitPadding: EdgeInsets.symmetric(
            vertical: (t.controlHeight - t.pillHeight) / 2),
        builder: (context, hovered) => Container(
          constraints: BoxConstraints(minHeight: t.pillHeight),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: t.keyFill, borderRadius: radius),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: t.pill.copyWith(
                      color: hovered ? t.accentHover : t.accent,
                      decoration: hovered ? TextDecoration.underline : null,
                      decorationColor: t.accentHover)),
              const SizedBox(width: 4),
              Icon(Icons.open_in_new, size: 12, color: t.accent),
            ],
          ),
        ),
      ),
    );
  }
}
