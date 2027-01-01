import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/services/claude_launcher.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

void askClaudeAboutPullRequest(BuildContext context, PullRequest pr) {
  final targets = context.read<AppState>().settings.claudeTargets;
  showDialog(
    context: context,
    builder: (_) => AskClaudeDialog(
      subject: pr.id,
      tasks: ClaudeLauncher.tasksForPullRequest(pr),
      promptFor: (task) => ClaudeLauncher.promptForPullRequest(pr, task),
      targetKey: pr.repo,
      initialTarget: targets[pr.repo] ?? pr.repo,
    ),
  );
}

void askClaudeAboutTicket(BuildContext context, Ticket t) {
  final app = context.read<AppState>();
  final targets = app.settings.claudeTargets;
  final linked = app.pullRequestsFor(t.key);
  // The ticket's own pull request says which project it is. Without one, use
  // the last choice for this Jira project, then a repo that has worked on it.
  final sameProject = app.pullRequests.where(
      (pr) => pr.ticketKeys.any((k) => k.startsWith('${t.projectKey}-')));
  final targetKey = linked.isNotEmpty ? linked.first.repo : t.projectKey;
  final fallback = linked.isNotEmpty
      ? linked.first.repo
      : (sameProject.isEmpty ? '' : sameProject.first.repo);
  showDialog(
    context: context,
    builder: (_) => AskClaudeDialog(
      subject: t.key,
      tasks: ClaudeLauncher.ticketTasks,
      promptFor: (task) => ClaudeLauncher.promptForTicket(t, task,
          url: app.creds?.browseUrl(t.key) ?? '', pullRequests: linked),
      targetKey: targetKey,
      initialTarget: targets[targetKey] ?? fallback,
    ),
  );
}

String claudeTaskLabel(AppLocalizations l10n, ClaudeTask task) =>
    switch (task) {
      ClaudeTask.test => l10n.claudeTaskTest,
      ClaudeTask.review => l10n.claudeTaskReview,
      ClaudeTask.fixComments => l10n.claudeTaskFixComments,
      ClaudeTask.implement => l10n.claudeTaskImplement,
      ClaudeTask.explain => l10n.claudeTaskExplain,
    };

class AskClaudeDialog extends StatefulWidget {
  final String subject;
  final List<ClaudeTask> tasks;
  final String Function(ClaudeTask) promptFor;

  /// What the chosen project is remembered under.
  final String targetKey;
  final String initialTarget;

  const AskClaudeDialog({
    super.key,
    required this.subject,
    required this.tasks,
    required this.promptFor,
    required this.targetKey,
    required this.initialTarget,
  });

  @override
  State<AskClaudeDialog> createState() => _AskClaudeDialogState();
}

class _AskClaudeDialogState extends State<AskClaudeDialog> {
  late final _target = TextEditingController(text: widget.initialTarget);
  late final _prompt =
      TextEditingController(text: widget.promptFor(widget.tasks.first));
  int _task = 0;
  String? _error;

  @override
  void dispose() {
    _target.dispose();
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final l10n = AppLocalizations.of(context);
    final target = _target.text.trim();
    if (!ClaudeLauncher.isValidTarget(target)) {
      setState(() => _error = l10n.claudeErrTarget);
      return;
    }
    final app = context.read<AppState>();
    final opened =
        await ClaudeLauncher.open(target: target, prompt: _prompt.text);
    if (opened) await app.rememberClaudeTarget(widget.targetKey, target);
    if (!mounted) return;
    if (opened) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = l10n.claudeErrNotInstalled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repos = context.watch<AppState>().knownRepos;
    return AlertDialog(
      title: Text(l10n.claudeDialogTitle(widget.subject),
          style: AppTypography.dialogTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DialogHint(l10n.claudeDialogHint),
              const SizedBox(height: 14),
              AppSegmentedControl(
                options: [
                  for (final t in widget.tasks) claudeTaskLabel(l10n, t)
                ],
                selectedIndex: _task,
                onSelect: (i) => setState(() {
                  _task = i;
                  _prompt.text = widget.promptFor(widget.tasks[i]);
                }),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.claudeTargetLabel,
                hint: l10n.claudeTargetHint,
                controller: _target,
                labelAbove: true,
              ),
              if (repos.length > 1) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in repos)
                      TagPill(
                          label: r,
                          color: AppColors.accent,
                          onTap: () => setState(() => _target.text = r)),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Text(l10n.claudePromptLabel,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textBody)),
              const SizedBox(height: 4),
              TextField(
                controller: _prompt,
                minLines: 8,
                maxLines: 14,
                maxLength: ClaudeLauncher.maxPromptLength,
                style: const TextStyle(fontSize: 12, height: 1.4),
                decoration: appInputDecoration(),
              ),
              if (_error != null)
                Text(_error!,
                    style: TextStyle(fontSize: 12, color: AppColors.errorText)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(onPressed: _open, child: Text(l10n.claudeOpen)),
      ],
    );
  }
}
