import 'package:url_launcher/url_launcher.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';

enum ClaudeTask { test, review, fixComments, implement, explain }

/// Opens Claude Code in a terminal, inside a project, with a prompt typed in.
///
/// Uses the claude-cli:// link that Claude Code registers with the system
/// (https://code.claude.com/docs/en/deep-links), so the app stays sandboxed
/// and nothing runs until the user presses Enter in the session.
class ClaudeLauncher {
  static const maxPromptLength = 5000;
  static const _maxDescriptionLength = 1000;

  static final _repoSlug = RegExp(r'^[A-Za-z0-9-]+/[\w.-]+$');
  static final _absolutePath = RegExp(r'^(/|[A-Za-z]:[\\/])');

  /// A target is a GitHub "owner/name" or an absolute folder path.
  static bool isValidTarget(String target) {
    final t = target.trim();
    if (_absolutePath.hasMatch(t)) {
      return !t.split(RegExp(r'[\\/]')).contains('..');
    }
    return _repoSlug.hasMatch(t);
  }

  static Uri buildUri({required String target, required String prompt}) {
    final t = target.trim();
    final param = _absolutePath.hasMatch(t) ? 'cwd' : 'repo';
    var q = prompt.trim();
    if (q.length > maxPromptLength) q = q.substring(0, maxPromptLength);
    // encodeComponent, not queryParameters: that one writes spaces as "+".
    return Uri.parse('claude-cli://open?$param=${Uri.encodeComponent(t)}'
        '&q=${Uri.encodeComponent(q)}');
  }

  /// False when Claude Code has not registered its link on this computer.
  static Future<bool> open({
    required String target,
    required String prompt,
  }) async {
    try {
      return await launchUrl(buildUri(target: target, prompt: prompt),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static List<ClaudeTask> tasksForPullRequest(PullRequest pr) => [
        ClaudeTask.test,
        ClaudeTask.review,
        if (pr.role == PrRole.author) ClaudeTask.fixComments,
      ];

  static const ticketTasks = [
    ClaudeTask.test,
    ClaudeTask.implement,
    ClaudeTask.explain,
  ];

  static const _testSteps = '''
1. Read the change and work out what it should do and what it could break.
2. Run the project's own checks: tests, type check and lint.
3. Start the app and use the changed behaviour for real, including edge cases, wrong input and different user roles.
4. Report what passed and what failed, with proof (output or screenshots). For each bug give the steps to reproduce and the file and line.''';

  static const _readOnly =
      'Do not push, merge, or post on GitHub or Jira unless I ask.';

  static String promptForPullRequest(PullRequest pr, ClaudeTask task) {
    final keys = pr.ticketKeys;
    final about = [
      '${pr.repo}#${pr.number}: ${_oneLine(pr.title)}',
      pr.url,
      'Branch: ${pr.branch} -> ${pr.baseBranch}',
      if (keys.isNotEmpty) 'Jira: ${keys.join(', ')}',
    ].join('\n');
    const worktree =
        'Check the branch out in a separate git worktree, so my current work is not touched.';
    return switch (task) {
      ClaudeTask.review => 'Review this pull request.\n\n$about\n\n'
          'Read the full diff and the code around it. Look for bugs, missing cases, '
          'security problems and missing tests. List the findings, most serious first, '
          'with file and line.\n$_readOnly',
      ClaudeTask.fixComments =>
        'Handle the open review comments on my pull request.\n\n$about\n\n'
            '$worktree Read every unresolved review thread and comment. Fix what is right, '
            'and tell me where you disagree and why. Run the checks, then show me the '
            'changes and a draft reply for each thread.\n$_readOnly',
      _ => 'Test this pull request like a careful QA engineer.\n\n$about\n\n'
          '$worktree\n$_testSteps\n$_readOnly',
    };
  }

  /// What can be asked about all of [prs] at once, the likeliest first.
  static List<ClaudeTask> tasksForPullRequests(List<PullRequest> prs) => [
        ClaudeTask.review,
        ClaudeTask.test,
        if (prs.every((pr) => pr.role == PrRole.author)) ClaudeTask.fixComments,
      ];

  /// What to do with each pull request of a list that follows this text.
  static String instructionsForPullRequests(ClaudeTask task) {
    const each = 'Take them one at a time and judge each on its own.';
    const worktrees =
        'Check each branch out in its own git worktree, so my current work is not touched.';
    return switch (task) {
      ClaudeTask.fixComments =>
        'Handle the open review comments on each of my pull requests listed below.\n\n'
            '$each $worktrees Read every unresolved review thread and comment. Fix what is '
            'right, and tell me where you disagree and why. Run the checks, then show me the '
            'changes and a draft reply for each thread.\n$_readOnly',
      ClaudeTask.test =>
        'Test each of the pull requests listed below like a careful QA engineer.\n\n'
            '$each $worktrees\n$_testSteps\n$_readOnly',
      _ => 'Review each of the pull requests listed below.\n\n'
          '$each Read the full diff and the code around it. Look for bugs, missing cases, '
          'security problems and missing tests. Give each pull request its own section with '
          'the findings, most serious first, with file and line. End with a short overview: '
          'which are ready to merge, and which are not and why.\n$_readOnly',
    };
  }

  static String promptForPullRequests(
          List<PullRequest> prs, String instructions) =>
      '${instructions.trim()}\n\nPull requests:\n${[
        for (final pr in prs)
          '- #${pr.number} ${_short(_oneLine(pr.title))}\n'
              '  ${pr.url} (${pr.branch} -> ${pr.baseBranch})',
      ].join('\n')}';

  static String _short(String s) =>
      s.length <= 100 ? s : '${s.substring(0, 100)}...';

  static String promptForTicket(
    Ticket t,
    ClaudeTask task, {
    required String url,
    List<PullRequest> pullRequests = const [],
  }) {
    var description = t.description.trim();
    if (description.length > _maxDescriptionLength) {
      description = '${description.substring(0, _maxDescriptionLength)}...';
    }
    final about = [
      '${t.key}: ${_oneLine(t.summary)}',
      url,
      'Status: ${t.status}, priority: ${t.priority}',
      for (final pr in pullRequests) 'Pull request: ${pr.url} (${pr.branch})',
      if (description.isNotEmpty) '\nTicket description:\n$description',
    ].join('\n');
    return switch (task) {
      ClaudeTask.implement => 'Work on this Jira ticket.\n\n$about\n\n'
          'First find the code involved and show me a short plan. Then make the change on a '
          'new branch, with tests, and check that it works in the running app.\n$_readOnly',
      ClaudeTask.explain => 'Help me understand and estimate this Jira ticket.\n\n$about\n\n'
          'Find the code involved. Explain what has to change, the risks, the open questions '
          'to ask, and a rough size. Do not change any files.',
      _ => 'Test this Jira ticket like a careful QA engineer.\n\n$about\n\n'
          'Find the branch or pull request for it and use a separate git worktree, so my '
          'current work is not touched.\n$_testSteps\n$_readOnly',
    };
  }

  static String _oneLine(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
}
