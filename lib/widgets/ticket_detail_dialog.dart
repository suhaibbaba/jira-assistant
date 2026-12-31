import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/status_menu.dart';
import 'package:triage/widgets/ui/ui.dart';

class TicketDetailDialog extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onAskClaude;

  const TicketDetailDialog(
      {super.key, required this.ticket, required this.onAskClaude});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    // The status can change while this is open.
    final t = app.ticketByKey(ticket.key) ?? ticket;
    final pullRequests = app.pullRequestsFor(t.key);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      KeyChip(
                          label: t.key, onTap: () => app.openInBrowser(t.key)),
                      const SizedBox(width: 10),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color:
                                DeskTheme.of(context).priorityColor(t.priority),
                            shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(t.priority,
                          style:
                              TextStyle(fontSize: 11, color: AppColors.text2)),
                      const Spacer(),
                      StatusMenu(ticket: t),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(t.summary,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: AppColors.text)),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.separator),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 28,
                      runSpacing: 10,
                      children: [
                        _field(l10n.detailAssignee,
                            t.assigneeName ?? l10n.detailUnassigned),
                        _field(l10n.detailProject,
                            l10n.detailProjectValue(t.projectName)),
                        _field(
                            l10n.detailType,
                            t.issueType.isEmpty
                                ? l10n.commonEmDash
                                : l10n.detailTypeValue(t.issueType)),
                        _field(
                            l10n.detailInStatus,
                            t.ageLabel.isEmpty
                                ? l10n.commonEmDash
                                : t.ageLabel),
                      ],
                    ),
                    if (t.description.isNotEmpty) ...[
                      _label(l10n.detailDescription),
                      Text(t.description, style: AppTypography.bodyLong),
                    ],
                    if (pullRequests.isNotEmpty) ...[
                      _label(l10n.detailPullRequests),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final pr in pullRequests)
                            StatusPill(
                                label: pr.id,
                                color: DeskTheme.of(context).review,
                                onTap: () => app.openPullRequest(pr)),
                        ],
                      ),
                    ],
                    if (t.comments.isNotEmpty) ...[
                      _label(l10n.detailComments),
                      for (final c in t.comments.reversed.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                              l10n.commentPreview(
                                  c.author, shortAgo(c.createdAt), c.text),
                              style: AppTypography.bodyLong),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Row(
                children: [
                  AskClaudeButton(label: l10n.claudeAsk, onTap: onAskClaude),
                  const Spacer(),
                  if (t.isEstimateRequest) ...[
                    TextButton(
                      onPressed: () {
                        app.markAttentionDone(t.key);
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.commonDone),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FilledButton(
                    onPressed: () => app.openInBrowser(t.key),
                    child: Text(l10n.detailOpenInJira),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 5),
        child: Text(s, style: AppTypography.detailLabel),
      );

  Widget _field(String k, String v) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: AppTypography.detailLabel),
          const SizedBox(height: 3),
          Text(v, style: AppTypography.bodyLong),
        ],
      );
}
