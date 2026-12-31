import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/ticket_card.dart';
import 'package:triage/widgets/ticket_detail_dialog.dart';

/// A [TicketCard] connected to the app: what it shows and what its buttons do.
class TicketTile extends StatelessWidget {
  final Ticket ticket;
  final int? dragIndex;
  final bool showAgePill;
  final bool alignWithDraggable;

  const TicketTile({
    super.key,
    required this.ticket,
    this.dragIndex,
    this.showAgePill = false,
    this.alignWithDraggable = false,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = ticket;
    // On teammates' tickets only conversations I joined are mine to answer.
    final joined =
        app.scope != ViewScope.team || t.comments.any((c) => c.isMine);
    return TicketCard(
      ticket: t,
      dragIndex: dragIndex,
      showAgePill: showAgePill,
      alignWithDraggable: alignWithDraggable,
      attentionMeta: t.isEstimateRequest ? app.attention.metaFor(t.key) : null,
      onMarkDone:
          t.isEstimateRequest ? () => app.markAttentionDone(t.key) : null,
      newComments: joined ? t.newComments(app.seenAt(t.key)) : const [],
      pullRequests: app.pullRequestsFor(t.key),
      onOpenPullRequest: app.openPullRequest,
      onAskClaude: () => askClaudeAboutTicket(context, t),
      onOpenInBrowser: () => app.openInBrowser(t.key),
      onTapDetail: () {
        app.markSeen(t.key);
        showDialog(
          context: context,
          builder: (dialogContext) => TicketDetailDialog(
            ticket: t,
            onAskClaude: () {
              Navigator.of(dialogContext).pop();
              askClaudeAboutTicket(context, t);
            },
          ),
        );
      },
    );
  }
}
