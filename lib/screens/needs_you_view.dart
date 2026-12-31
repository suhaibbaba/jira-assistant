import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/pull_request_tile.dart';
import 'package:triage/widgets/ticket_tile.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Only what waits for me, from Jira and GitHub, in one list.
class NeedsYouView extends StatelessWidget {
  const NeedsYouView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final mine = app.needsYou;

    List<Widget> section(String title, List<Widget> cards) => [
          if (cards.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.only(bottom: t.cardGap),
              child: SectionHeader(title: title, count: cards.length),
            ),
            ...cards,
            SizedBox(height: t.cardGap),
          ],
        ];
    List<Widget> tickets(List<Ticket> list, {bool age = false}) => [
          for (final ticket in list)
            TicketTile(
                key: ValueKey(ticket.key), ticket: ticket, showAgePill: age),
        ];

    final rows = [
      ...section(l10n.needsYouComments, tickets(mine.comments)),
      ...section(l10n.needsYouPullRequests, [
        for (final pr in mine.pullRequests)
          PullRequestTile(key: ValueKey(pr.id), pr: pr),
      ]),
      ...section(l10n.needsYouEstimates, tickets(mine.estimates)),
      ...section(l10n.needsYouAging, tickets(mine.aging, age: true)),
      if (mine.count == 0)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Center(
            child: app.isSyncing
                ? const CircularProgressIndicator(strokeWidth: 2.5)
                : Text(l10n.needsYouEmpty,
                    textAlign: TextAlign.center, style: t.bodySecondary),
          ),
        ),
    ];

    return VerticalClip(
      child: ListView.builder(
        clipBehavior: Clip.none,
        padding:
            EdgeInsets.fromLTRB(t.pagePadding, t.gap, t.pagePadding, t.gap),
        itemCount: rows.length,
        itemBuilder: (_, i) => rows[i],
      ),
    );
  }
}
