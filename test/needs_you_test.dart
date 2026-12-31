import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:triage/models/needs_you.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/services/jira_service.dart';
import 'package:triage/state/app_state.dart';

import 'support/demo_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('search', () {
    const creds = JiraCredentials(domain: 'x.test', email: 'a', token: 't');
    JiraService paged({int failAt = -1}) =>
        JiraService(creds, client: MockClient((req) async {
          if (!req.url.path.endsWith('/search/jql')) {
            return http.Response('{}', 404);
          }
          final page =
              int.parse(req.url.queryParameters['nextPageToken'] ?? '0');
          if (page == failAt) return http.Response('busy', 503);
          return http.Response(
              jsonEncode({
                'issues': [
                  // The first ticket of a page repeats the one before it.
                  for (var i = page * 100 - (page > 0 ? 1 : 0);
                      i < page * 100 + (page == 2 ? 30 : 100);
                      i++)
                    {'key': 'A-$i', 'fields': {}}
                ],
                if (page < 2) 'nextPageToken': '${page + 1}',
              }),
              200);
        }));

    test('reads every page and keeps each ticket once', () async {
      final result = await paged().search('x');
      expect(result.ok, isTrue);
      expect(result.tickets.map((t) => t.key).toSet(), hasLength(230));
      expect(result.tickets, hasLength(230));
    });

    test('a failed page fails the search instead of losing tickets', () async {
      final result = await paged(failAt: 1).search('x');
      expect(result.ok, isFalse);
      expect(result.tickets, isEmpty);
    });
  });

  group('turn log', () {
    TurnEvent event(String id) => TurnEvent(id: id, title: id, body: '');
    final now = DateTime(2027);

    test('is silent on the first read, then tells each event once', () {
      final log = TurnLog();
      expect(log.take('jira', [event('a')], now), isEmpty);
      expect(log.take('jira', [event('a'), event('b')], now).single.id, 'b');
      expect(log.take('jira', [event('a'), event('b')], now), isEmpty);
      // Gone for one sync and back again is not news.
      log.take('jira', [], now);
      expect(log.take('jira', [event('b')], now), isEmpty);
    });

    test('a new source is silent too, even next to a known one', () {
      final log = TurnLog()..take('jira', [], now);
      expect(log.take('github:me', [event('p')], now), isEmpty);
    });
  });

  test('lists what waits for me whichever tickets are on screen', () async {
    final app = await demoState(comments: {
      'SHOP-101': [demoComment('Sara', DateTime.now())],
      // Answered already.
      'SHOP-102': [
        demoComment('Sara', DateTime(2026)),
        demoComment('me', DateTime(2026, 2)),
      ],
    });
    expect(app.needsYou.comments.map((t) => t.key), ['SHOP-101']);
    // 41 waits for my review and 42 had changes requested.
    expect(app.needsYou.pullRequests.map((pr) => pr.number), {41, 42});

    app.setScope(ViewScope.team);
    expect(app.needsYou.comments.map((t) => t.key), ['SHOP-101']);

    await app.markSeen('SHOP-101');
    expect(app.needsYou.comments, isEmpty);
    await app.signOut();
  });

  test('a new comment notifies once, and not when switched off', () async {
    final comments = <String, List<Map<String, dynamic>>>{};
    final notifications = FakeNotifications();
    final app =
        await demoState(comments: comments, notifications: notifications);
    expect(notifications.shown, isEmpty);

    comments['SHOP-101'] = [demoComment('Sara', DateTime.now())];
    await app.sync();
    await app.sync();
    expect(notifications.shown, ['Sara commented on SHOP-101']);

    app.setNotifications(false);
    comments['SHOP-102'] = [demoComment('Omar', DateTime.now())];
    await app.sync();
    expect(notifications.shown, hasLength(1));
    // Switching it on again does not bring up old news.
    app.setNotifications(true);
    await app.sync();
    expect(notifications.shown, hasLength(1));
    await app.signOut();
  });

  test('many at once become one notification', () async {
    final comments = <String, List<Map<String, dynamic>>>{};
    final notifications = FakeNotifications();
    final app =
        await demoState(comments: comments, notifications: notifications);
    for (var i = 100; i < 105; i++) {
      comments['SHOP-$i'] = [demoComment('Sara', DateTime.now())];
    }
    await app.sync();
    expect(notifications.shown, ['5 new things need you']);
    await app.signOut();
  });
}
