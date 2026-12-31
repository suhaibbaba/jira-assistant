import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/app_button.dart';
import 'package:triage/widgets/ui/glass_surface.dart';

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const StatusPill(
      {super.key, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final radius = BorderRadius.circular(t.pillHeight / 2);
    Widget pill(bool hovered) => Container(
          constraints: BoxConstraints(minHeight: t.pillHeight),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: color.withValues(alpha: hovered ? 0.18 : 0.1),
              borderRadius: radius),
          child: Text(label, style: t.pill.copyWith(color: color)),
        );
    if (onTap == null) return pill(false);
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: radius,
        hitPadding: EdgeInsets.symmetric(
            vertical: (t.controlHeight - t.pillHeight) / 2),
        builder: (_, hovered) => pill(hovered),
      ),
    );
  }
}

/// A quiet one-line quote of the latest comment.
class CommentPreview extends StatelessWidget {
  final String text;
  const CommentPreview(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Row(
      children: [
        Icon(Icons.chat_bubble_outline,
            size: t.smallIconSize, color: t.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.replaceAll(RegExp(r'\s+'), ' '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodySecondary,
          ),
        ),
      ],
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

/// The one card shape every list uses.
class AppCard extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const AppCard({super.key, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: t.cardGap),
      child: RepaintBoundary(
        child: GlassSurface(
          borderRadius: t.cardRadius,
          blur: t.blurCards,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              hoverColor: t.rowHover,
              focusColor: t.keyFill,
              hoverDuration: DeskTheme.motion(context),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
