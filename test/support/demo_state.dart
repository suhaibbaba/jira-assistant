import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/services/github_service.dart';
import 'package:triage/services/notification_service.dart';
import 'package:triage/state/app_state.dart';

const _statuses = [
  ('To Do', 'new'),
  ('Need Clarification', 'indeterminate'),
  ('In Progress', 'indeterminate'),
  ('In Review', 'indeterminate'),
  ('Pending Staging', 'indeterminate'),
  ('Staging Validation', 'indeterminate'),
  ('Pending Production', 'indeterminate'),
  ("Won't Do", 'done'),
  ('Done', 'done'),
];

const _summaries = [
  'Checkout total is wrong when a voucher is removed',
  'Let store managers export the weekly sales report, with one sheet for each '
      'branch and a summary that finance can import without editing it first',
  'Add opening hours to the branch page',
];

Map<String, dynamic> _status(int i) => {
      'id': '$i',
      'name': _statuses[i].$1,
      'statusCategory': {'key': _statuses[i].$2},
    };

Map<String, dynamic> _issue(int i) => {
      'key': 'SHOP-${100 + i}',
      'fields': {
        'summary': _summaries[i % _summaries.length],
        'status': _status(i % 4 == 3 ? 2 : 0),
        'priority': {'name': 'Medium'},
        'issuetype': {
          'name': const ['Task', 'Story', 'Bug'][i % 3]
        },
        'statuscategorychangedate': DateTime.now()
            .subtract(Duration(hours: 9 * i + 1))
            .toIso8601String(),
        'project': i.isEven
            ? {'key': 'SHOP', 'name': 'Shop'}
            : {'key': 'BACK', 'name': 'Back office'},
        'assignee':
            i % 5 == 4 ? null : {'displayName': 'Sam Lee', 'accountId': 'me'},
        'updated': DateTime.now()
            .subtract(Duration(hours: 3 * i + 1))
            .toIso8601String(),
      },
    };

Map<String, dynamic> _pullRequest(int number, {String? decision}) => {
      'number': number,
      'title': 'Keep the voucher discount in step with the cart',
      'url': 'https://github.com/o/shop/pull/$number',
      'updatedAt': '2026-01-01T00:00:00Z',
      'headRefName': 'feature/SHOP-100-voucher',
      'baseRefName': 'main',
      'mergeable': 'MERGEABLE',
      'reviewDecision': decision,
      'additions': 120,
      'deletions': 14,
      'changedFiles': 6,
      'repository': {'nameWithOwner': 'o/shop'},
      'author': {'login': 'samlee'},
    };

/// Collects notifications instead of showing them.
class FakeNotifications extends NotificationService {
  final shown = <String>[];

  @override
  Future<void> prepare() async {}

  @override
  Future<void> show(String title, String body) async => shown.add(title);
}

Map<String, dynamic> demoComment(String author, DateTime at) => {
      'author': {'displayName': author, 'accountId': author},
      'created': at.toIso8601String(),
      'body': 'Can you check this?',
    };

/// An [AppState] signed in to a made-up Jira and GitHub. Nothing it does
/// reaches the network or the real storage.
Future<AppState> demoState(
    {int tickets = 9,
    bool github = true,
    bool users = true,
    FakeNotifications? notifications,
    Map<String, List<Map<String, dynamic>>> comments = const {}}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  // ignore: invalid_use_of_visible_for_testing_member
  FlutterSecureStorage.setMockInitialValues({});

  http.Response json(Object body) => http.Response(jsonEncode(body), 200,
      headers: {'content-type': 'application/json; charset=utf-8'});

  final app = AppState(
    notifications: notifications ?? FakeNotifications(),
    jiraClient: MockClient((req) async => switch (req.url.path) {
          '/rest/api/3/myself' =>
            json({'accountId': 'me', 'displayName': 'Mia Me'}),
          '/rest/api/3/search/jql' => json({
              'issues': [
                for (var i = 0; i < tickets; i++)
                  if (_issue(i) case final issue)
                    {
                      ...issue,
                      'fields': {
                        ...issue['fields'] as Map<String, dynamic>,
                        'comment': {'comments': comments[issue['key']] ?? []},
                      },
                    }
              ]
            }),
          final p when p.endsWith('/statuses') => json([
              {
                'statuses': [
                  for (var i = 0; i < _statuses.length; i++) _status(i)
                ]
              }
            ]),
          '/rest/api/3/issue/SHOP-900' =>
            json({..._issue(1), 'key': 'SHOP-900'}),
          '/rest/api/3/users/search' when users => json([
              if (req.url.queryParameters['startAt'] == '0')
                for (final (name, type, active) in [
                  ('Sara Novak', 'atlassian', true),
                  ('Omar Haddad', 'atlassian', true),
                  ('Samir Old', 'atlassian', false),
                  ('Sales Bot', 'app', true),
                ])
                  {
                    'displayName': name,
                    'accountId': name,
                    'accountType': type,
                    'active': active
                  }
            ]),
          _ => http.Response('{}', 404),
        }),
    github: GithubService(
      client: MockClient((_) async => json({
            'data': {
              'viewer': {'login': 'me'},
              'requested': {
                'issueCount': 1,
                'nodes': [_pullRequest(41)]
              },
              'mine': {
                'issueCount': 2,
                'nodes': [
                  _pullRequest(42, decision: 'CHANGES_REQUESTED'),
                  _pullRequest(43),
                ]
              },
            }
          })),
    ),
  );
  app.settings.team = [TeamMember(name: 'Sam Lee', email: 'sam@x.test')];
  await app.connect('x.test', 'me@x.test', 'token');
  if (github) await app.addGithubAccount('token');
  return app;
}
