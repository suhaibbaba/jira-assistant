import 'package:flutter_test/flutter_test.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/services/claude_launcher.dart';

const pr = PullRequest(
  role: PrRole.author,
  me: 'me',
  repo: 'acme/web',
  number: 5,
  title: 'OMA-1: Fix\nthe list',
  url: 'https://github.com/acme/web/pull/5',
  author: 'me',
  branch: 'fix/OMA-1-list',
  baseBranch: 'main',
);

void main() {
  test('a repo and a folder use different link parameters', () {
    final repo = ClaudeLauncher.buildUri(target: 'acme/web', prompt: 'hi');
    expect(repo.toString(), 'claude-cli://open?repo=acme%2Fweb&q=hi');
    expect(
        ClaudeLauncher.buildUri(target: '/Users/me/my web', prompt: 'hi')
            .queryParameters['cwd'],
        '/Users/me/my web');
  });

  test('spaces, line breaks and symbols survive', () {
    const prompt = 'a + b & c=d?\nnext #1 100%';
    final uri = ClaudeLauncher.buildUri(target: 'acme/web', prompt: prompt);
    expect(uri.queryParameters['q'], prompt);
    expect(uri.toString(), contains('a%20%2B%20b'));
  });

  test('targets', () {
    for (final ok in ['acme/web', '/Users/me/web', r'C:\code\web']) {
      expect(ClaudeLauncher.isValidTarget(ok), isTrue, reason: ok);
    }
    for (final bad in ['', 'web', '../web', '/a/../b', 'a/b/c', r'\\srv\x']) {
      expect(ClaudeLauncher.isValidTarget(bad), isFalse, reason: bad);
    }
  });

  test('a prompt for several pull requests lists them after my own words', () {
    final p = ClaudeLauncher.promptForPullRequests([pr, pr], 'Only security. ');
    expect(p, startsWith('Only security.\n\nPull requests:\n- #5 OMA-1: Fix'));
    expect(pr.url.allMatches(p), hasLength(2));
    for (final task in ClaudeLauncher.tasksForPullRequests([pr])) {
      final many = ClaudeLauncher.promptForPullRequests(List.filled(15, pr),
          ClaudeLauncher.instructionsForPullRequests(task));
      expect(many.length, lessThan(ClaudeLauncher.maxPromptLength));
    }
  });

  test('every prompt names its subject and fits in a link', () {
    for (final task in ClaudeLauncher.tasksForPullRequest(pr)) {
      final p = ClaudeLauncher.promptForPullRequest(pr, task);
      expect(p, contains('acme/web#5: OMA-1: Fix the list'));
      expect(p, contains(pr.url));
    }
    final ticket = Ticket.fromJson({
      'key': 'OMA-1',
      'fields': {'summary': 'List', 'description': 'x' * 9000},
    });
    for (final task in ClaudeLauncher.ticketTasks) {
      final p = ClaudeLauncher.promptForTicket(ticket, task,
          url: 'https://x.atlassian.net/browse/OMA-1', pullRequests: [pr]);
      expect(p, contains('OMA-1: List'));
      expect(p, contains(pr.url));
      expect(p.length, lessThan(ClaudeLauncher.maxPromptLength));
    }
  });
}
