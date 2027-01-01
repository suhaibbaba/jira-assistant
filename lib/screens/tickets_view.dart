import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/desk_page.dart';
import 'package:triage/widgets/ticket_group.dart';
import 'package:triage/widgets/ticket_row.dart';

/// The tickets the filters let through, by status.
class TicketsView extends StatelessWidget {
  const TicketsView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final grouped = app.groupedByStatus;
    List<Ticket> found(String status) =>
        [...?grouped[status]?.where(app.isTicketFound)];

    final attention = found('Needs Attention');
    final groups = [
      if (attention.isNotEmpty)
        TicketGroup<Ticket>(
          id: 'needs attention',
          title: l10n.statusNeedsAttention,
          dotColor: t.statusColor('needs attention'),
          items: attention,
          rowBuilder: (ticket, isLast) => TicketRow(
              key: ValueKey(ticket.key), ticket: ticket, isLast: isLast),
        ),
      for (final s in app.statuses)
        if (found(s.name) case final tickets when tickets.isNotEmpty)
          TicketGroup<Ticket>(
            id: 'status:${s.name}',
            title: s.name,
            dotColor: t.statusColor(s.name, s.category),
            items: tickets,
            rowBuilder: (ticket, isLast) => TicketRow(
                key: ValueKey(ticket.key), ticket: ticket, isLast: isLast),
            onReorder: (list) => app.reorderWithin(s.name, list),
          ),
    ];

    return DeskPage(
      title: l10n.mainTickets,
      slivers: groups,
      empty: groups.isEmpty
          ? Text(
              app.search.trim().isEmpty
                  ? l10n.boardNoTicketsMatch
                  : l10n.searchNothing,
              style: t.bodySecondary)
          : null,
    );
  }
}
