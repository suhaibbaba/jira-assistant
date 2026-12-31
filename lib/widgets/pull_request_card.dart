import 'package:flutter/material.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

class PullRequestCard extends StatelessWidget {
  final PullRequest pr;
  final DateTime? seenAt;
  final VoidCallback onOpen;
  final VoidCallback onAskClaude;
  final ValueChanged<String> onOpenTicket;

  const PullRequestCard({
    super.key,
    required this.pr,
    required this.seenAt,
    required this.onOpen,
    required this.onAskClaude,
    required this.onOpenTicket,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final comment = pr.latestWaitingComment(seenAt);

    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.controlHeight),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final key in pr.ticketKeys)
                        KeyChip(label: key, onTap: () => onOpenTicket(key)),
                      Text(pr.id, style: t.bodySecondary),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(pr.updatedLabel, style: t.bodySecondary),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(pr.title,
              maxLines: 2, overflow: TextOverflow.ellipsis, style: t.cardTitle),
          const SizedBox(height: 5),
          Text(
              '${l10n.prMeta(pr.author, pr.branch, pr.baseBranch)}   '
              '${l10n.prSize(pr.additions, pr.deletions, pr.changedFiles)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySecondary),
          if (comment != null) ...[
            const SizedBox(height: 5),
            CommentPreview(l10n.commentPreview(
                comment.author, shortAgo(comment.createdAt), comment.text)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child:
                    Wrap(spacing: 8, runSpacing: 8, children: _pills(l10n, t)),
              ),
              const SizedBox(width: 8),
              AskClaudeButton(label: l10n.claudeAsk, onTap: onAskClaude),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _pills(AppLocalizations l10n, DeskTheme t) {
    final flags = pr.flags(seenAt: seenAt);
    final pills = [
      for (final f in flags)
        switch (f) {
          PrFlag.reviewRequested =>
            StatusPill(label: l10n.prFlagReviewRequested, color: t.review),
          PrFlag.changesRequested =>
            StatusPill(label: l10n.prFlagChangesRequested, color: t.danger),
          PrFlag.openThreads => StatusPill(
              label: l10n.prFlagOpenThreads(pr.threadsWaitingForMe.length),
              color: t.warning),
          PrFlag.newComments => StatusPill(
              label: l10n.prFlagNewComments(pr.newComments(seenAt).length),
              color: t.accent),
          PrFlag.checksFailing =>
            StatusPill(label: l10n.prFlagChecksFailing, color: t.danger),
          PrFlag.conflicts =>
            StatusPill(label: l10n.prFlagConflicts, color: t.danger),
          PrFlag.updatedSinceReview =>
            StatusPill(label: l10n.prFlagUpdated, color: t.review),
          PrFlag.readyToMerge =>
            StatusPill(label: l10n.prFlagReady, color: t.success),
        },
      if (pr.isDraft)
        StatusPill(label: l10n.prStateDraft, color: t.textSecondary),
      if (pr.checksRunning)
        StatusPill(label: l10n.prStateChecksRunning, color: t.textSecondary),
    ];
    if (pills.isNotEmpty) return pills;
    return [
      pr.reviewDecision == 'APPROVED'
          ? StatusPill(label: l10n.prStateApproved, color: t.success)
          : StatusPill(label: l10n.prStateWaiting, color: t.textSecondary),
    ];
  }
}
