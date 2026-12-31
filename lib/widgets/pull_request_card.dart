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
    final pills = _pills(l10n);
    final comment = pr.latestWaitingComment(seenAt);

    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(pr.id,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text2)),
                    for (final key in pr.ticketKeys)
                      KeyChip(label: key, onTap: () => onOpenTicket(key)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(pr.updatedLabel,
                  style: TextStyle(fontSize: 11, color: AppColors.text3)),
            ],
          ),
          const SizedBox(height: 4),
          Text(pr.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardSummary),
          const SizedBox(height: 4),
          Text(
              '${l10n.prMeta(pr.author, pr.branch, pr.baseBranch)}   '
              '${l10n.prSize(pr.additions, pr.deletions, pr.changedFiles)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.text2)),
          if (comment != null) ...[
            const SizedBox(height: 6),
            CommentPreview(l10n.commentPreview(
                comment.author, shortAgo(comment.createdAt), comment.text)),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Wrap(spacing: 6, runSpacing: 4, children: pills),
              ),
              const SizedBox(width: 8),
              AskClaudeButton(label: l10n.claudeAsk, onTap: onAskClaude),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _pills(AppLocalizations l10n) {
    final flags = pr.flags(seenAt: seenAt);
    final pills = [
      for (final f in flags)
        switch (f) {
          PrFlag.reviewRequested => StatusPill(
              label: l10n.prFlagReviewRequested, color: AppColors.review),
          PrFlag.changesRequested => StatusPill(
              label: l10n.prFlagChangesRequested, color: AppColors.errorText),
          PrFlag.openThreads => StatusPill(
              label: l10n.prFlagOpenThreads(pr.threadsWaitingForMe.length),
              color: AppColors.warningText),
          PrFlag.newComments => StatusPill(
              label: l10n.prFlagNewComments(pr.newComments(seenAt).length),
              color: AppColors.accent),
          PrFlag.checksFailing => StatusPill(
              label: l10n.prFlagChecksFailing, color: AppColors.errorText),
          PrFlag.conflicts =>
            StatusPill(label: l10n.prFlagConflicts, color: AppColors.errorText),
          PrFlag.updatedSinceReview =>
            StatusPill(label: l10n.prFlagUpdated, color: AppColors.review),
          PrFlag.readyToMerge =>
            StatusPill(label: l10n.prFlagReady, color: AppColors.successText),
        },
      if (pr.isDraft)
        StatusPill(label: l10n.prStateDraft, color: AppColors.text2),
      if (pr.checksRunning)
        StatusPill(label: l10n.prStateChecksRunning, color: AppColors.text2),
    ];
    if (pills.isNotEmpty) return pills;
    return [
      pr.reviewDecision == 'APPROVED'
          ? StatusPill(
              label: l10n.prStateApproved, color: AppColors.successText)
          : StatusPill(label: l10n.prStateWaiting, color: AppColors.text2),
    ];
  }
}
