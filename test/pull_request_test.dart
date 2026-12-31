import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/services/github_service.dart';

const me = 'me';

Map<String, dynamic> comment(String author, String at, {bool bot = false}) => {
      'createdAt': at,
      'bodyText': 'hello from $author',
      'author': {'__typename': bot ? 'Bot' : 'User', 'login': author},
    };

Map<String, dynamic> thread(List<Map<String, dynamic>> comments,
        {bool resolved = false}) =>
    {
      'isResolved': resolved,
      'comments': {'nodes': comments},
    };

Map<String, dynamic> prJson({
  int number = 1,
  String title = 'Fix it',
  String branch = 'feature/OMA-12-fix',
  String? decision,
  String? checks,
  String mergeable = 'MERGEABLE',
  String committed = '2026-01-01T00:00:00Z',
  String? myReviewAt,
  List<Map<String, dynamic>> comments = const [],
  List<Map<String, dynamic>> threads = const [],
}) =>
    {
      'number': number,
      'title': title,
      'url': 'https://github.com/o/r/pull/$number',
      'headRefName': branch,
      'baseRefName': 'main',
      'mergeable': mergeable,
      'reviewDecision': decision,
      'repository': {'nameWithOwner': 'o/r'},
      'author': {'login': 'someone'},
      'latestReviews': {
        'nodes': [
          if (myReviewAt != null)
            {
              'submittedAt': myReviewAt,
              'author': {'login': me}
            }
        ]
      },
      'comments': {'nodes': comments},
      'reviewThreads': {'nodes': threads},
      'commits': {
        'nodes': [
          {
            'commit': {
              'committedDate': committed,
              'statusCheckRollup': checks == null ? null : {'state': checks},
            }
          }
        ]
      },
    };

PullRequest pr(Map<String, dynamic> json, PrRole role) =>
    PullRequest.fromJson(json, role: role, me: me);

void main() {
  group('flags on my own pull request', () {
    test('nothing going on needs nothing from me', () {
      expect(pr(prJson(), PrRole.author).flags(), isEmpty);
    });

    test('changes requested, failing checks and conflicts', () {
      final p = pr(
          prJson(
              decision: 'CHANGES_REQUESTED',
              checks: 'FAILURE',
              mergeable: 'CONFLICTING'),
          PrRole.author);
      expect(p.flags(), {
        PrFlag.changesRequested,
        PrFlag.checksFailing,
        PrFlag.conflicts,
      });
    });

    test('approved is ready only when nothing is left open', () {
      expect(
          pr(prJson(decision: 'APPROVED', checks: 'SUCCESS'), PrRole.author)
              .flags(),
          {PrFlag.readyToMerge});
      expect(
          pr(prJson(decision: 'APPROVED', checks: 'PENDING'), PrRole.author)
              .flags(),
          isEmpty);
    });

    test('a thread waits for me until I answer or it is resolved', () {
      final asked = comment('sara', '2026-01-02T00:00:00Z');
      final answered = comment(me, '2026-01-03T00:00:00Z');
      final p = pr(
          prJson(threads: [
            thread([asked]),
            thread([asked, answered]),
            thread([asked], resolved: true),
          ]),
          PrRole.author);
      expect(p.threadsWaitingForMe, hasLength(1));
      expect(p.flags(), {PrFlag.openThreads});
    });

    test('new comments skip bots, my own, answered and already seen ones', () {
      final p = pr(
          prJson(comments: [
            comment('sara', '2026-01-01T00:00:00Z'),
            comment(me, '2026-01-02T00:00:00Z'),
            comment('sara', '2026-01-03T00:00:00Z'),
            comment('ci', '2026-01-04T00:00:00Z', bot: true),
          ]),
          PrRole.author);
      expect(p.newComments(null), hasLength(1));
      expect(p.newComments(DateTime.utc(2026, 1, 5)), isEmpty);
    });
  });

  group('flags on pull requests I reviewed', () {
    test('commits after my review bring it back', () {
      PullRequest reviewed(String committed) => pr(
          prJson(committed: committed, myReviewAt: '2026-01-05T00:00:00Z'),
          PrRole.reviewed);
      expect(reviewed('2026-01-06T00:00:00Z').flags(),
          {PrFlag.updatedSinceReview});
      expect(reviewed('2026-01-04T00:00:00Z').flags(), isEmpty);
    });

    test('threads I took no part in are not mine to answer', () {
      final p = pr(
          prJson(threads: [
            thread([comment('sara', '2026-01-02T00:00:00Z')]),
            thread([
              comment(me, '2026-01-02T00:00:00Z'),
              comment('sara', '2026-01-03T00:00:00Z'),
            ]),
          ]),
          PrRole.reviewed);
      expect(p.threadsWaitingForMe, hasLength(1));
    });
  });

  test('ticket keys come from the branch, then the title', () {
    expect(pr(prJson(), PrRole.author).ticketKeys, {'OMA-12'});
    expect(
        pr(prJson(branch: 'fix-list', title: 'OMA-7: Fix'), PrRole.author)
            .ticketKeys,
        {'OMA-7'});
    expect(
        pr(prJson(branch: 'feature/OMA-0-docs'), PrRole.author).ticketKeys,
        isEmpty);
  });

  test('ticket comments: mine reset the count, apps are ignored', () {
    Map<String, dynamic> c(String id, String at, {String type = 'atlassian'}) =>
        {
          'created': at,
          'body': 'text',
          'author': {'accountId': id, 'accountType': type, 'displayName': id},
        };
    final t = Ticket.fromJson({'key': 'A-1', 'fields': <String, dynamic>{}},
        comments: TicketComment.listFromJira([
          c('robot', '2026-01-05T00:00:00.000+0000', type: 'app'),
          c('sara', '2026-01-04T00:00:00.000+0000'),
          c(me, '2026-01-03T00:00:00.000+0000'),
          c('sara', '2026-01-02T00:00:00.000+0000'),
        ], myAccountId: me));
    expect(t.newComments(null), hasLength(1));
    expect(t.newComments(DateTime.utc(2026, 1, 6)), isEmpty);
  });

  group('GithubService', () {
    Future<PullRequestResult> fetch(int status, Object body) =>
        GithubService(client: MockClient((req) async {
          expect(req.headers['Authorization'], 'Bearer tok');
          expect(jsonDecode(req.body)['query'], isNot(contains('mutation')));
          return http.Response(jsonEncode(body), status);
        })).fetch('tok');

    Map<String, dynamic> page(List<Map<String, dynamic>> nodes, [int? count]) =>
        {'issueCount': count ?? nodes.length, 'nodes': nodes};

    test('asked again to review outranks an earlier review', () async {
      final r = await fetch(200, {
        'data': {
          'viewer': {'login': me},
          'mine': page([prJson(number: 2)]),
          'requested': page([prJson()]),
          'reviewed': page([prJson()], 80),
        }
      });
      expect(r.login, me);
      expect(r.truncated, isTrue);
      expect({for (final p in r.pullRequests) p.number: p.role},
          {1: PrRole.reviewRequested, 2: PrRole.author});
    });

    test('reports a rejected token and an empty answer', () async {
      expect((await fetch(401, {})).error, GithubError.auth);
      expect((await fetch(200, {'errors': []})).error, GithubError.server);
    });
  });
}
