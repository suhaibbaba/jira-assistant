import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/desk_row.dart';
import 'package:triage/widgets/status_pill.dart';
import 'package:triage/widgets/ticket_detail_dialog.dart';
import 'package:triage/widgets/ui/ui.dart';

/// One ticket on one line. Its cells are always in the same places, so a list
/// of them lines up.
class TicketRow extends StatelessWidget {
  final Ticket ticket;
  final bool isLast;

  /// Points out the age, in lists of tickets that waited too long.
  final bool highlightAge;

  const TicketRow({
    super.key,
    required this.ticket,
    this.isLast = false,
    this.highlightAge = false,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final columns = RowColumns.of(context);
    final comments = app.newCommentsOn(ticket);
    final sent =
        ticket.isEstimateRequest ? app.attention.metaFor(ticket.key) : null;
    final from = sent == null
        ? null
        : l10n.cardAttentionFrom(sent.requestedBy, sent.agoLabel);

    return DeskRow(
      onTap: () => _openDetail(context, app),
      isLast: isLast,
      children: [
        Tooltip(
          message: ticket.priority,
          child: DeskDot(t.priorityColor(ticket.priority)),
        ),
        RowKey(label: ticket.key, onTap: () => app.openInBrowser(ticket.key)),
        if (columns.type) _TypeCell(ticket.issueType),
        RowTitle(ticket.summary),
        if (from != null && columns.notes)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: t.noteMaxWidth),
            child: Text(from,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.muted.copyWith(color: t.warning)),
          ),
        if (comments.isNotEmpty)
          RowNote(
            icon: Icon(Icons.chat_bubble_outline,
                size: t.rowIcon, color: t.accent),
            count: comments.length,
            tooltip: l10n.commentPreview(comments.last.author,
                shortAgo(comments.last.createdAt), comments.last.text),
          ),
        for (final pr in app.pullRequestsFor(ticket.key))
          RowNote(
            icon: PullRequestIcon(size: t.rowIcon, color: t.review),
            tooltip: pr.id,
            onTap: () => app.openPullRequest(pr),
          ),
        if (columns.project && app.showsSeveralProjects)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: t.projectMaxWidth),
            child: Text(ticket.projectName,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.muted),
          ),
        StatusPill(ticket: ticket),
        RowAge(ticket.ageLabel,
            tooltip: l10n.cardAgePill(ticket.ageLabel, ticket.status),
            highlight: highlightAge),
        Tooltip(
          message: ticket.assigneeName ?? l10n.detailUnassigned,
          child: DeskAvatar(name: ticket.assigneeName, size: t.rowAvatar),
        ),
        if (ticket.isEstimateRequest)
          DeskIconButton(
            icon: Icons.check,
            tooltip: from == null
                ? l10n.cardMarkDone
                : '${l10n.cardMarkDone} · $from',
            onTap: () => app.markAttentionDone(ticket.key),
            size: t.rowButtonSize,
            iconSize: t.rowIcon,
            color: t.success,
            fill: t.controlFill,
            hoverFill: t.keyFill,
          ),
        RowAskClaude(
            tooltip: l10n.claudeAsk,
            onTap: () => askClaudeAboutTicket(context, ticket)),
      ],
    );
  }

  void _openDetail(BuildContext context, AppState app) {
    app.markSeen(ticket.key);
    showDialog(
      context: context,
      builder: (dialogContext) => TicketDetailDialog(
        ticket: ticket,
        onAskClaude: () {
          Navigator.of(dialogContext).pop();
          askClaudeAboutTicket(context, ticket);
        },
      ),
    );
  }
}

class _TypeCell extends StatelessWidget {
  final String type;
  const _TypeCell(this.type);

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return SizedBox(
      width: t.typeWidth,
      child: type.isEmpty
          ? null
          : Row(
              children: [
                SizedBox.square(
                  dimension: t.typeMark,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: t.typeColor(type), borderRadius: t.markRadius),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(type,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.muted),
                ),
              ],
            ),
    );
  }
}
