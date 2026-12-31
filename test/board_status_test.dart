import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/services/jira_service.dart';

const creds = JiraCredentials(domain: 'x.test', email: 'a@x.test', token: 't');

Map<String, dynamic> status(String id, String name, String category) => {
      'id': id,
      'name': name,
      'statusCategory': {'key': category},
    };

void main() {
  final project = [
    {
      'statuses': [
        status('1', 'To Do', 'new'),
        status('2', 'Done', 'done'),
        status('3', 'QA', 'indeterminate'),
        status('4', 'Archived', 'done'),
      ]
    }
  ];

  JiraService jira(Map<String, (int, Object)> routes,
          {void Function(http.Request)? onPost}) =>
      JiraService(creds, client: MockClient((req) async {
        if (req.method == 'POST') onPost?.call(req);
        final (code, body) = routes[req.url.path] ?? (404, {});
        return http.Response(code == 204 ? '' : jsonEncode(body), code);
      }));

  test('statuses follow the board columns', () async {
    final list = await jira({
      '/rest/api/3/project/OMA/statuses': (200, project),
      '/rest/agile/1.0/board': (
        200,
        {
          'values': [
            {'id': 9}
          ]
        }
      ),
      '/rest/agile/1.0/board/9/configuration': (
        200,
        {
          'columnConfig': {
            'columns': [
              {
                'statuses': [
                  {'id': '1'}
                ]
              },
              {
                'statuses': [
                  {'id': '3'}
                ]
              },
              {
                'statuses': [
                  {'id': '2'}
                ]
              },
            ]
          }
        }
      ),
    }).boardStatuses('OMA');
    expect(list!.map((s) => s.name), ['To Do', 'QA', 'Done']);
  });

  test('without a readable board, every project status is used', () async {
    final list = await jira({
      '/rest/api/3/project/OMA/statuses': (200, project),
      '/rest/agile/1.0/board': (403, {}),
    }).boardStatuses('OMA');
    expect(list, hasLength(4));
    expect(await jira({}).boardStatuses('OMA'), isNull);
  });

  const path = '/rest/api/3/issue/OMA-1/transitions';

  test('a move that needs more fields is marked', () async {
    final moves = await jira({
      path: (
        200,
        {
          'transitions': [
            {'id': '11', 'to': status('3', 'QA', 'indeterminate')},
            {
              'id': '12',
              'to': status('2', 'Done', 'done'),
              'fields': {
                'resolution': {'required': true, 'hasDefaultValue': false}
              }
            },
          ]
        }
      )
    }).transitions('OMA-1');
    expect(moves!.map((m) => m.needsJira), [false, true]);
  });

  test('changing the status sends the move and reports refusals', () async {
    late http.Request sent;
    expect(
        await jira({path: (204, {})}, onPost: (r) => sent = r)
            .applyTransition('OMA-1', '11'),
        isNull);
    expect(jsonDecode(sent.body), {
      'transition': {'id': '11'}
    });
    expect(
        await jira({
          path: (
            400,
            {
              'errorMessages': ['Not allowed now.']
            }
          )
        }).applyTransition('OMA-1', '11'),
        'Not allowed now.');
    expect(await jira({path: (403, {})}).applyTransition('OMA-1', '11'),
        contains('not allowed'));
  });

  group('settings', () {
    test('any status shows by default, except finished ones', () {
      final s = AppSettings();
      expect(s.isStatusVisible('QA', 'indeterminate'), isTrue);
      expect(s.isStatusVisible('Done', 'done'), isFalse);
      s.statusVisible['Done'] = true;
      expect(s.isStatusVisible('Done', 'done'), isTrue);
    });

    test('old settings keep what was switched off', () {
      final s = AppSettings.fromRawJson(jsonEncode({
        'statuses': ['New', 'Review']
      }));
      expect(s.statusVisible,
          {'Blocked': false, 'Need Clarification': false, 'In Progress': false});
      final again = AppSettings.fromRawJson(s.toRawJson());
      expect(again.statusVisible, s.statusVisible);
      expect(again.themeMode, 'system');
    });

    test('statuses without a rule age only when not started', () {
      final s = AppSettings();
      expect(s.agingRuleFor(const BoardStatus('To Do', 'new')).alertEnabled,
          isTrue);
      expect(
          s.agingRuleFor(const BoardStatus('QA', 'indeterminate')).alertEnabled,
          isFalse);
    });
  });
}
