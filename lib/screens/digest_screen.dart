import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ticket_group.dart';
import 'package:triage/widgets/ticket_row.dart';

class DigestScreen extends StatelessWidget {
  const DigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final aging = app.agingTickets;
    final newTickets = app.newTickets;

    return Scaffold(
      backgroundColor: t.pageBase,
      appBar: AppBar(
        title: Row(
          children: [
            Text(l10n.digestTitle,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            Text(
                l10n.digestDateSeparator(
                    DateFormat('EEE, MMM d').format(DateTime.now())),
                style: TextStyle(fontSize: 12, color: AppColors.text2)),
          ],
        ),
        shape:
            Border(bottom: BorderSide(color: AppColors.separator, width: 0.5)),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.fromLTRB(t.pageLeft, 18, t.pageRight, 18),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: AppRadius.br12,
              ),
              child: Row(
                children: [
                  Icon(Icons.hourglass_bottom,
                      size: 20, color: AppColors.goldText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.digestAgingBanner(aging.length),
                            style: AppTypography.bannerTitle),
                        Text(l10n.digestAgingSubtitle,
                            style: TextStyle(
                                color: AppColors.goldText, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (aging.isNotEmpty)
            TicketGroup<Ticket>(
              id: 'digest:aging',
              title: l10n.digestSectionAging,
              dotColor: t.warning,
              items: aging,
              rowBuilder: (ticket, isLast) => TicketRow(
                  key: ValueKey(ticket.key),
                  ticket: ticket,
                  isLast: isLast,
                  highlightAge: true),
            ),
          if (newTickets.isNotEmpty)
            TicketGroup<Ticket>(
              id: 'digest:new',
              title: l10n.digestSectionNew,
              dotColor: t.accent,
              items: newTickets,
              rowBuilder: (ticket, isLast) => TicketRow(
                  key: ValueKey(ticket.key), ticket: ticket, isLast: isLast),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  t.pageLeft, 12, t.pageRight, t.pageBottom),
              child: Center(
                  child: Text(l10n.digestFooter, style: AppTypography.caption)),
            ),
          ),
        ],
      ),
    );
  }
}
