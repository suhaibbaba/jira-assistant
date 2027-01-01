import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/desk_page.dart';
import 'package:triage/widgets/pull_request_row.dart';
import 'package:triage/widgets/ticket_group.dart';
import 'package:triage/widgets/ticket_row.dart';

/// Only what waits for me, from Jira and GitHub, in one list.
class NeedsYouView extends StatelessWidget {
  const NeedsYouView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final mine = app.needsYou;

    Widget? tickets(String id, String title, Color dot, List<Ticket> all,
        {bool age = false}) {
      final items = all.where(app.isTicketFound).toList();
      if (items.isEmpty) return null;
      return TicketGroup<Ticket>(
        id: 'needs:$id',
        title: title,
        dotColor: dot,
        items: items,
        rowBuilder: (ticket, isLast) => TicketRow(
            key: ValueKey(ticket.key),
            ticket: ticket,
            isLast: isLast,
            highlightAge: age),
      );
    }

    final prs = mine.pullRequests.where(app.isPullRequestFound).toList();
    final groups = [
      tickets('comments', l10n.needsYouComments, t.accent, mine.comments),
      if (prs.isNotEmpty)
        TicketGroup<PullRequest>(
          id: 'needs:pull requests',
          title: l10n.needsYouPullRequests,
          dotColor: t.review,
          items: prs,
          rowBuilder: (pr, isLast) =>
              PullRequestRow(key: ValueKey(pr.id), pr: pr, isLast: isLast),
        ),
      tickets('estimates', l10n.needsYouEstimates, t.success, mine.estimates),
      tickets('aging', l10n.needsYouAging, t.warning, mine.aging, age: true),
    ].nonNulls.toList();

    return DeskPage(
      title: l10n.mainNeedsYou,
      slivers: groups,
      empty: groups.isNotEmpty
          ? null
          : app.isSyncing && mine.count == 0
              ? const CircularProgressIndicator(strokeWidth: 2.5)
              : Text(mine.count == 0 ? l10n.needsYouEmpty : l10n.searchNothing,
                  textAlign: TextAlign.center, style: t.bodySecondary),
    );
  }
}
