import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/app_button.dart';

/// A one-line message above the page title or a list.
class DeskBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color? fill;
  final VoidCallback? onTap;
  final Widget? action;

  const DeskBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.fill,
    this.onTap,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final message = ConstrainedBox(
      constraints: BoxConstraints(minHeight: t.controlHeight),
      child: Row(
        children: [
          Icon(icon, size: t.toolIcon, color: color),
          SizedBox(width: t.gap),
          Expanded(child: Text(text, style: t.button.copyWith(color: color))),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      decoration: BoxDecoration(
          color: fill ?? t.groupFill, borderRadius: t.groupBarRadius),
      child: Row(
        children: [
          Expanded(
            child: onTap == null
                ? message
                : Semantics(
                    button: true,
                    child: DeskPressable(
                      onTap: onTap,
                      borderRadius: t.filterRadius,
                      builder: (_, __) => message,
                    ),
                  ),
          ),
          if (action != null) ...[SizedBox(width: t.gap), action!],
        ],
      ),
    );
  }
}
