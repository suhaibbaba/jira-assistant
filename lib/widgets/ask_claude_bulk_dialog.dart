import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/services/claude_launcher.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/ui/ui.dart';

/// True once Claude was opened for all of [prs].
Future<bool> askClaudeAboutPullRequests(
        BuildContext context, List<PullRequest> prs) async =>
    await showDialog<bool>(
        context: context, builder: (_) => AskClaudeBulkDialog(prs: prs)) ??
    false;

/// One request for several pull requests. Claude works inside one project at
/// a time, so each project gets its own session with its own pull requests.
class AskClaudeBulkDialog extends StatefulWidget {
  final List<PullRequest> prs;
  const AskClaudeBulkDialog({super.key, required this.prs});

  @override
  State<AskClaudeBulkDialog> createState() => _AskClaudeBulkDialogState();
}

class _AskClaudeBulkDialogState extends State<AskClaudeBulkDialog> {
  late final _tasks = ClaudeLauncher.tasksForPullRequests(widget.prs);
  late final _instructions = TextEditingController(
      text: ClaudeLauncher.instructionsForPullRequests(_tasks.first));

  /// The projects still to open, each with its pull requests.
  final _byRepo = <String, List<PullRequest>>{};
  final _targets = <String, TextEditingController>{};
  int _task = 0;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final pr in widget.prs) {
      (_byRepo[pr.repo] ??= []).add(pr);
    }
    final known = context.read<AppState>().settings.claudeTargets;
    for (final repo in _byRepo.keys) {
      _targets[repo] = TextEditingController(text: known[repo] ?? repo);
    }
  }

  @override
  void dispose() {
    _instructions.dispose();
    for (final target in _targets.values) {
      target.dispose();
    }
    super.dispose();
  }

  Future<void> _open() async {
    final l10n = AppLocalizations.of(context);
    final app = context.read<AppState>();
    final sessions = [
      for (final MapEntry(key: repo, value: prs) in _byRepo.entries)
        (
          repo: repo,
          target: _targets[repo]!.text.trim(),
          prompt: ClaudeLauncher.promptForPullRequests(prs, _instructions.text),
        ),
    ];
    // All are checked first, so that none opens when another can't.
    for (final s in sessions) {
      final error = !ClaudeLauncher.isValidTarget(s.target)
          ? l10n.claudeErrTarget
          : s.prompt.length > ClaudeLauncher.maxPromptLength
              ? l10n.claudeErrTooLong(s.repo)
              : null;
      if (error != null) return setState(() => _error = error);
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    for (final (i, s) in sessions.indexed) {
      // Gives the terminal time to open one window before the next.
      if (i > 0) await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      if (!await ClaudeLauncher.open(target: s.target, prompt: s.prompt)) {
        if (!mounted) return;
        return setState(() {
          _busy = false;
          _error = l10n.claudeErrNotInstalled;
        });
      }
      await app.rememberClaudeTarget(s.repo, s.target);
      // Trying again after a failure must not open this one twice.
      _byRepo.remove(s.repo);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.claudeBulkTitle(widget.prs.length),
          style: AppTypography.dialogTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DialogHint(l10n.claudeBulkHint(_targets.length)),
              const SizedBox(height: 14),
              AppSegmentedControl(
                options: [for (final t in _tasks) claudeTaskLabel(l10n, t)],
                selectedIndex: _task,
                onSelect: (i) => setState(() {
                  _task = i;
                  _instructions.text =
                      ClaudeLauncher.instructionsForPullRequests(_tasks[i]);
                }),
              ),
              const SizedBox(height: 14),
              Text(l10n.claudeBulkPromptLabel,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textBody)),
              const SizedBox(height: 4),
              TextField(
                controller: _instructions,
                minLines: 6,
                maxLines: 12,
                style: const TextStyle(fontSize: 12, height: 1.4),
                decoration: appInputDecoration(),
              ),
              for (final MapEntry(key: repo, value: prs)
                  in _byRepo.entries) ...[
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.claudeBulkProject(
                      repo, prs.map((pr) => '#${pr.number}').join(', ')),
                  hint: l10n.claudeTargetHint,
                  controller: _targets[repo],
                  labelAbove: true,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!,
                    style: TextStyle(fontSize: 12, color: AppColors.errorText)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: _busy ? null : _open, child: Text(l10n.claudeOpen)),
      ],
    );
  }
}
