import 'package:flutter/material.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/attention_item.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/status_menu.dart';
import 'package:triage/widgets/ui/ui.dart';

/// One ticket. Every card has the same rows in the same places, so a list of
/// them lines up: key, project and date; summary; status and actions.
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
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    return AppCard(
      onTap: onTapDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _topRow(l10n, t),
          const SizedBox(height: 5),
          Text(ticket.summary,
              maxLines: 2, overflow: TextOverflow.ellipsis, style: t.cardTitle),
          if (newComments.isNotEmpty) ...[
            const SizedBox(height: 5),
            CommentPreview(l10n.commentPreview(newComments.last.author,
                shortAgo(newComments.last.createdAt), newComments.last.text)),
          ],
          if (attentionMeta != null) ...[
            const SizedBox(height: 5),
            _attentionRow(l10n, t, attentionMeta!),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusMenu(ticket: ticket),
                    if (newComments.isNotEmpty)
                      StatusPill(
                          label: l10n.cardNewComments(newComments.length),
                          color: t.accent),
                    for (final pr in pullRequests)
                      StatusPill(
                          label: pr.id,
                          color: t.review,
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

  Widget _topRow(AppLocalizations l10n, DeskTheme t) {
    final assignee = ticket.assigneeName;
    return Row(
      children: [
        KeyChip(label: ticket.key, onTap: onOpenInBrowser),
        const SizedBox(width: 10),
        Container(
          width: t.dotSize,
          height: t.dotSize,
          decoration: BoxDecoration(
              color: t.priorityColor(ticket.priority), shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: ticket.priority, style: t.body),
              const WidgetSpan(child: SizedBox(width: 10)),
              TextSpan(
                  text: ticket.issueType.isNotEmpty
                      ? l10n.cardProjectWithType(
                          ticket.projectName, ticket.issueType)
                      : l10n.cardProjectOnly(ticket.projectName)),
            ]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodySecondary,
          ),
        ),
        const SizedBox(width: 12),
        if (showAgePill && ticket.timeInStatus != null)
          StatusPill(
              label: l10n.cardAgePill(ticket.ageLabel, ticket.status),
              color: t.warning)
        else
          Text(ticket.updatedLabel, style: t.bodySecondary),
        const SizedBox(width: 12),
        Tooltip(
          message: assignee ?? l10n.detailUnassigned,
          child: CircleAvatar(
            radius: t.avatarSize / 2,
            backgroundColor: assignee == null ? t.segmentTrack : t.avatar,
            child: assignee == null
                ? Icon(Icons.person_outline,
                    size: t.iconSize, color: t.textSecondary)
                : ExcludeSemantics(
                    child: Text(ticket.assigneeInitials, style: t.avatarText)),
          ),
        ),
        if (dragIndex == null && alignWithDraggable) const SizedBox(width: 28),
        if (dragIndex != null) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: l10n.boardDragToReorder,
            excludeFromSemantics: true,
            child: Semantics(
              label: l10n.boardDragToReorder,
              child: ReorderableDragStartListener(
                index: dragIndex!,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: SizedBox(
                    width: 24,
                    height: t.controlHeight,
                    child: Icon(Icons.drag_indicator,
                        size: t.iconSize, color: t.textSecondary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _attentionRow(AppLocalizations l10n, DeskTheme t, AttentionMeta meta) {
    return Container(
      constraints: BoxConstraints(minHeight: t.controlHeight),
      padding: const EdgeInsets.only(left: 14),
      decoration:
          BoxDecoration(color: t.warningFill, borderRadius: t.noteRadius),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.cardAttentionFrom(meta.requestedBy, meta.agoLabel),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.button.copyWith(color: t.warning),
            ),
          ),
          if (onMarkDone != null)
            DeskButton(
                label: l10n.cardMarkDone, icon: Icons.check, onTap: onMarkDone),
        ],
      ),
    );
  }
}
