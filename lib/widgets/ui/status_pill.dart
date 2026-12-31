import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const StatusPill(
      {super.key, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12), borderRadius: AppRadius.br5),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
    if (onTap == null) return pill;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: pill),
    );
  }
}

/// A quiet one-line quote of the latest comment.
class CommentPreview extends StatelessWidget {
  final String text;
  const CommentPreview(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(Icons.chat_bubble_outline, size: 12, color: AppColors.text3),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text.replaceAll(RegExp(r'\s+'), ' '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: AppColors.text2),
            ),
          ),
        ],
      );
}

class AskClaudeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const AskClaudeButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.auto_awesome, size: 14),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.claude,
          backgroundColor: AppColors.claude.withValues(alpha: 0.12),
          textStyle: const TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 12,
              fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.br6),
        ),
      );
}

/// The one card shape every list uses.
class AppCard extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const AppCard({super.key, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        elevation: 0,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.br10,
          side: BorderSide(color: AppColors.separator),
        ),
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.accent.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: child,
          ),
        ),
      );
}
