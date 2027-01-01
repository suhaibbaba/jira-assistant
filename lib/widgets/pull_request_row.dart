import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/desk_row.dart';
import 'package:triage/widgets/ui/ui.dart';

/// One pull request on one line, with its cells where a ticket has them.
class PullRequestRow extends StatelessWidget {
  final PullRequest pr;
  final bool isLast;

  /// Null where pull requests can't be selected.
  final bool? selected;
  final VoidCallback? onSelect;

  const PullRequestRow({
    super.key,
    required this.pr,
    this.isLast = false,
    this.selected,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final columns = RowColumns.of(context);
    final seenAt = app.seenAt(pr.id);
    final comment = pr.latestWaitingComment(seenAt);
    final states = _states(l10n, t, seenAt);
    final (label, color) = states.first;
    void open() => app.openPullRequest(pr);

    return DeskRow(
      onTap: open,
      isLast: isLast,
      children: [
        if (selected case final on?)
          Semantics(
            checked: on,
            label: l10n.prSelect('#${pr.number}'),
            child: DeskPressable(
              onTap: onSelect,
              borderRadius: t.filterRadius,
              hitPadding: const EdgeInsets.symmetric(vertical: 8),
              builder: (_, __) => DeskCheckbox(on),
            ),
          ),
        Tooltip(message: label, child: DeskDot(color)),
        RowKey(label: '#${pr.number}', onTap: open),
        Expanded(
          child: Tooltip(
            message: '${pr.title}\n'
                '${l10n.prMeta(pr.author, pr.branch, pr.baseBranch)}\n'
                '${l10n.prSize(pr.additions, pr.deletions, pr.changedFiles)}',
            constraints: const BoxConstraints(maxWidth: 420),
            child: Row(children: [RowTitle(pr.title)]),
          ),
        ),
        if (comment != null)
          RowNote(
            icon: Icon(Icons.chat_bubble_outline,
                size: t.rowIcon, color: t.accent),
            tooltip: l10n.commentPreview(
                comment.author, shortAgo(comment.createdAt), comment.text),
          ),
        if (columns.notes)
          for (final key in pr.ticketKeys.take(1))
            RowKey(label: key, onTap: () => app.openInBrowser(key)),
        if (columns.project)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: t.projectMaxWidth),
            child: Text(pr.repo.split('/').last,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.muted),
          ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: t.pillMaxWidth),
          child: Tooltip(
            message: states.map((s) => s.$1).join('\n'),
            child: TagPill(
                label: states.length == 1
                    ? label
                    : '+${states.length - 1} · $label',
                color: color),
          ),
        ),
        RowAge(compactAge(pr.updatedAt), tooltip: pr.updatedLabel),
        Tooltip(
          message: pr.author,
          child: DeskAvatar(name: pr.author, size: t.rowAvatar),
        ),
        RowAskClaude(
            tooltip: l10n.claudeAsk,
            onTap: () => askClaudeAboutPullRequest(context, pr)),
      ],
    );
  }

  /// What is going on, the most pressing first. Never empty.
  List<(String, Color)> _states(
      AppLocalizations l10n, DeskTheme t, DateTime? seenAt) {
    final states = [
      for (final f in pr.flags(seenAt: seenAt))
        switch (f) {
          PrFlag.reviewRequested => (l10n.prFlagReviewRequested, t.review),
          PrFlag.changesRequested => (l10n.prFlagChangesRequested, t.danger),
          PrFlag.openThreads => (
              l10n.prFlagOpenThreads(pr.threadsWaitingForMe.length),
              t.warning
            ),
          PrFlag.newComments => (
              l10n.prFlagNewComments(pr.newComments(seenAt).length),
              t.accent
            ),
          PrFlag.checksFailing => (l10n.prFlagChecksFailing, t.danger),
          PrFlag.conflicts => (l10n.prFlagConflicts, t.danger),
          PrFlag.updatedSinceReview => (l10n.prFlagUpdated, t.review),
          PrFlag.readyToMerge => (l10n.prFlagReady, t.success),
        },
      if (pr.isDraft) (l10n.prStateDraft, t.textSecondary),
      if (pr.checksRunning) (l10n.prStateChecksRunning, t.textSecondary),
    ];
    if (states.isNotEmpty) return states;
    return [
      pr.reviewDecision == 'APPROVED'
          ? (l10n.prStateApproved, t.success)
          : (l10n.prStateWaiting, t.textSecondary),
    ];
  }
}
