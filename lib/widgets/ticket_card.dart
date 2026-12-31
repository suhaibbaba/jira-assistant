import 'package:flutter/material.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/attention_item.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/status_menu.dart';
import 'package:triage/widgets/ui/ui.dart';

/// One ticket. Every card has the same four rows in the same places, so a
/// list of them lines up: key and date, summary, project, status and actions.
class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onOpenInBrowser;
  final VoidCallback onTapDetail;
  final VoidCallback onAskClaude;
  final bool showAgePill;

  /// Position in a list that can be reordered; null when it can't be.
  final int? dragIndex;

  /// Leaves the handle's space empty, next to cards that do have one.
  final bool alignWithDraggable;

  final AttentionMeta? attentionMeta;
  final VoidCallback? onMarkDone;
  final List<TicketComment> newComments;
  final List<PullRequest> pullRequests;
  final ValueChanged<PullRequest> onOpenPullRequest;

  const TicketCard({
    super.key,
    required this.ticket,
    required this.onOpenInBrowser,
    required this.onTapDetail,
    required this.onAskClaude,
    required this.onOpenPullRequest,
    this.showAgePill = false,
    this.dragIndex,
    this.alignWithDraggable = false,
    this.attentionMeta,
    this.onMarkDone,
    this.newComments = const [],
    this.pullRequests = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: onTapDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _topRow(l10n, t),
          const SizedBox(height: 6),
          Text(t.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardSummary),
          const SizedBox(height: 4),
          Text(
              t.issueType.isNotEmpty
                  ? l10n.cardProjectWithType(t.projectName, t.issueType)
                  : l10n.cardProjectOnly(t.projectName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.text2)),
          if (newComments.isNotEmpty) ...[
            const SizedBox(height: 8),
            CommentPreview(l10n.commentPreview(newComments.last.author,
                shortAgo(newComments.last.createdAt), newComments.last.text)),
          ],
          if (attentionMeta != null) ...[
            const SizedBox(height: 8),
            _attentionRow(l10n, attentionMeta!),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusMenu(ticket: t),
                    if (newComments.isNotEmpty)
                      StatusPill(
                          label: l10n.cardNewComments(newComments.length),
                          color: AppColors.accent),
                    for (final pr in pullRequests)
                      StatusPill(
                          label: pr.id,
                          color: AppColors.review,
                          onTap: () => onOpenPullRequest(pr)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AskClaudeButton(label: l10n.claudeAsk, onTap: onAskClaude),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topRow(AppLocalizations l10n, Ticket t) {
    return SizedBox(
      height: 22,
      child: Row(
        children: [
          KeyChip(label: t.key, onTap: onOpenInBrowser),
          const SizedBox(width: 10),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
                color: AppColors.priorityColor(t.priority),
                shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(t.priority,
              style: TextStyle(fontSize: 11, color: AppColors.text2)),
          const Spacer(),
          if (showAgePill && t.timeInStatus != null)
            StatusPill(
                label: l10n.cardAgePill(t.ageLabel, t.status),
                color: AppColors.goldText)
          else
            Text(t.updatedLabel,
                style: TextStyle(fontSize: 11, color: AppColors.text3)),
          const SizedBox(width: 10),
          Tooltip(
            message: t.assigneeName ?? l10n.detailUnassigned,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: t.assigneeName == null
                  ? AppColors.track
                  : AppColors.avatarColor(t.assigneeName!),
              child: t.assigneeName == null
                  ? Icon(Icons.person_outline, size: 13, color: AppColors.text3)
                  : Text(t.assigneeInitials,
                      style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
            ),
          ),
          if (dragIndex == null && alignWithDraggable)
            const SizedBox(width: 24),
          if (dragIndex != null) ...[
            const SizedBox(width: 6),
            Tooltip(
              message: l10n.boardDragToReorder,
              child: ReorderableDragStartListener(
                index: dragIndex!,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Icon(Icons.drag_indicator,
                      size: 18, color: AppColors.dragHandle),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _attentionRow(AppLocalizations l10n, AttentionMeta meta) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
      decoration:
          BoxDecoration(color: AppColors.goldSoft, borderRadius: AppRadius.br7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.cardAttentionFrom(meta.requestedBy, meta.agoLabel),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.goldText),
            ),
          ),
          if (onMarkDone != null)
            TextButton.icon(
              onPressed: onMarkDone,
              icon: const Icon(Icons.check, size: 15),
              label: Text(l10n.cardMarkDone),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldText,
                textStyle: const TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }
}
