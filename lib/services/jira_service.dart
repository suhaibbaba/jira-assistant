import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:triage/models/board_status.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/models/person.dart';
import 'package:triage/models/settings.dart';

enum SyncErrorKind { none, network, auth, server, unknown }

class SyncResult {
  final List<Ticket> tickets;
  final SyncErrorKind error;
  final String? message;
  const SyncResult(this.tickets, {this.error = SyncErrorKind.none, this.message});

  bool get ok => error == SyncErrorKind.none;
}

class JiraService {
  final JiraCredentials creds;
  final http.Client _client;
  JiraService(this.creds, {http.Client? client})
      : _client = client ?? http.Client();

  static const _fields =
      'summary,priority,status,assignee,project,created,updated,issuetype,description,statuscategorychangedate,comment';

  String? _accountId;

  /// My name in Jira, once a search has run.
  String? myName;

  Map<String, String> get _headers {
    final basic = base64Encode(utf8.encode('${creds.email}:${creds.token}'));
    return {
      'Authorization': 'Basic $basic',
      'Accept': 'application/json',
    };
  }

  /// My Jira account id, used to tell my comments from other people's.
  Future<void> _loadAccountId() async {
    if (_accountId != null) return;
    try {
      final res = await _client.get(Uri.https(creds.cleanDomain, '/rest/api/3/myself'),
              headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final me = jsonDecode(res.body) as Map;
        _accountId = me['accountId']?.toString();
        myName = me['displayName']?.toString();
      }
    } catch (_) {}
  }

  Future<Ticket> _toTicket(Map<String, dynamic> issue,
      {bool asEstimate = false}) async {
    final field = issue['fields']?['comment'];
    var raw = field is Map ? field['comments'] as List? ?? [] : [];
    // Jira includes only one page of comments; long threads need the newest.
    if (field is Map && (field['total'] ?? 0) > raw.length) {
      raw = await _latestComments(issue['key'].toString()) ?? raw;
    }
    return Ticket.fromJson(issue,
        isEstimateRequest: asEstimate,
        myAccountId: _accountId,
        myEmail: creds.email,
        comments: TicketComment.listFromJira(raw,
            myAccountId: _accountId, myEmail: creds.email));
  }

  Future<List<dynamic>?> _latestComments(String key) async {
    try {
      final res = await _client.get(
              Uri.https(creds.cleanDomain, '/rest/api/3/issue/$key/comment',
                  {'orderBy': '-created', 'maxResults': '20'}),
              headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as Map)['comments'] as List?;
      }
    } catch (_) {}
    return null;
  }

  /// Stops a search that would never end; far more than anyone works on.
  static const _maxPages = 30;

  /// Every ticket [jql] finds. Jira hands them out in pages.
  Future<SyncResult> search(String jql) async {
    if (creds.email.trim().isEmpty || creds.token.trim().isEmpty) {
      return const SyncResult([],
          error: SyncErrorKind.auth,
          message: 'Missing email or token — reconnect.');
    }

    try {
      await _loadAccountId();
      final issues = <Map<String, dynamic>>[];
      String? nextPage;
      for (var page = 0; page < _maxPages; page++) {
        final res = await _client
            .get(
                Uri.https(creds.cleanDomain, '/rest/api/3/search/jql', {
                  'jql': jql,
                  'maxResults': '100',
                  'fields': _fields,
                  if (nextPage != null) 'nextPageToken': nextPage,
                }),
                headers: _headers)
            .timeout(const Duration(seconds: 20));
        debugPrint('[Jira] search page $page status ${res.statusCode}');
        // Half a list would make the rest look deleted, so one failed page
        // fails the whole search.
        if (res.statusCode != 200) return _searchError(res);

        final data = jsonDecode(res.body) as Map<String, dynamic>;
        issues.addAll(
            (data['issues'] as List? ?? []).whereType<Map<String, dynamic>>());
        nextPage = data['nextPageToken']?.toString();
        if (nextPage == null) break;
      }
      // A ticket that changes meanwhile can turn up on two pages.
      final byKey = {for (final i in issues) i['key']: i};
      return SyncResult(await Future.wait(byKey.values.map(_toTicket)));
    } catch (e) {
      debugPrint('[Jira] exception: $e');
      return SyncResult(const [],
          error: SyncErrorKind.network,
          message: 'Could not reach Jira: ${e.runtimeType}');
    }
  }

  SyncResult _searchError(http.Response res) {
    if (res.statusCode == 401) {
      return const SyncResult([],
          error: SyncErrorKind.auth,
          message: '401 Unauthorized — check email + API token.');
    }
    if (res.statusCode == 403) {
      return const SyncResult([],
          error: SyncErrorKind.auth,
          message: '403 Forbidden — the token is missing a required scope.');
    }
    final snippet =
        res.body.length > 200 ? '${res.body.substring(0, 200)}…' : res.body;
    return SyncResult(const [],
        error: SyncErrorKind.server,
        message: 'Jira returned ${res.statusCode}: $snippet');
  }

  Future<Ticket?> fetchOne(String key, {bool asEstimate = false}) async {
    final uri =
        Uri.https(creds.cleanDomain, '/rest/api/3/issue/$key', {'fields': _fields});
    try {
      await _loadAccountId();
      final res =
          await _client.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        return await _toTicket(jsonDecode(res.body) as Map<String, dynamic>,
            asEstimate: asEstimate);
      }
    } catch (_) {}
    return null;
  }

  Future<dynamic> _getJson(String path, [Map<String, String>? query]) async {
    try {
      final res = await _client
          .get(Uri.https(creds.cleanDomain, path, query), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) return jsonDecode(utf8.decode(res.bodyBytes));
      debugPrint('[Jira] $path status ${res.statusCode}');
    } catch (e) {
      debugPrint('[Jira] $path exception: ${e.runtimeType}');
    }
    return null;
  }

  /// The names of everyone who can sign in, without apps and closed accounts.
  /// Null when Jira does not let this account see its users.
  Future<List<Person>?> people() async {
    const pageSize = 1000;
    final found = <String, Person>{};
    // Jira may return short pages, so only an empty one is the end.
    for (var page = 0; page < 10; page++) {
      final users = await _getJson('/rest/api/3/users/search',
          {'startAt': '${page * pageSize}', 'maxResults': '$pageSize'});
      if (users is! List) return found.isEmpty ? null : found.values.toList();
      if (users.isEmpty) break;
      for (final u in users.whereType<Map>()) {
        final name = (u['displayName'] ?? '').toString().trim();
        final id = u['accountId']?.toString();
        if (u['accountType'] == 'atlassian' &&
            u['active'] != false &&
            name.isNotEmpty) {
          found[id ?? name] = Person(name: name, accountId: id);
        }
      }
    }
    return found.values.toList();
  }

  /// The statuses on the project's board, in column order. Projects without a
  /// readable board give every status their workflows use. Null on failure.
  Future<List<BoardStatus>?> boardStatuses(String projectKey) async {
    final types = await _getJson('/rest/api/3/project/$projectKey/statuses');
    if (types is! List) return null;
    final byId = <String, BoardStatus>{
      for (final type in types.whereType<Map>())
        for (final s in (type['statuses'] as List? ?? [])
            .whereType<Map<String, dynamic>>())
          s['id'].toString(): BoardStatus.fromJira(s),
    };

    final boards = await _getJson('/rest/agile/1.0/board',
        {'projectKeyOrId': projectKey, 'maxResults': '1'});
    final values = boards is Map ? boards['values'] as List? ?? [] : [];
    final config = values.isEmpty
        ? null
        : await _getJson(
            '/rest/agile/1.0/board/${values.first['id']}/configuration');
    final board = config is Map ? config : const {};
    final columns = board['columnConfig']?['columns'] as List? ?? [];
    final onBoard = [
      for (final c in columns.whereType<Map>())
        for (final s in (c['statuses'] as List? ?? []).whereType<Map>())
          if (byId[s['id'].toString()] case final status?) status,
    ];
    return onBoard.isNotEmpty ? onBoard : byId.values.toList();
  }

  /// The moves the workflow allows for this ticket now. Null on failure.
  Future<List<StatusTransition>?> transitions(String key) async {
    final data = await _getJson('/rest/api/3/issue/$key/transitions',
        {'expand': 'transitions.fields'});
    if (data is! Map) return null;
    return (data['transitions'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(StatusTransition.fromJira)
        .toList();
  }

  /// Moves a ticket to another status: the only thing the app writes to Jira.
  /// Returns null when it worked, otherwise what Jira said.
  Future<String?> applyTransition(String key, String transitionId) async {
    try {
      final res = await _client
          .post(
            Uri.https(
                creds.cleanDomain, '/rest/api/3/issue/$key/transitions'),
            headers: {..._headers, 'Content-Type': 'application/json'},
            body: jsonEncode({
              'transition': {'id': transitionId}
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode == 204) return null;
      if (res.statusCode == 401 || res.statusCode == 403) {
        return 'your Jira token is not allowed to change tickets.';
      }
      try {
        final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
        final said = [
          ...(body['errorMessages'] as List? ?? []),
          ...(body['errors'] as Map? ?? {}).values,
        ].join(' ');
        if (said.isNotEmpty) return said;
      } catch (_) {}
      return 'Jira returned ${res.statusCode}.';
    } catch (_) {
      return 'could not reach Jira.';
    }
  }

  static String myJql(String customJql) {
    if (customJql.trim().isNotEmpty) return customJql.trim();
    return 'assignee = currentUser() AND resolution = EMPTY ORDER BY updated DESC';
  }

  /// What can need me, whichever tickets are on screen.
  static const involvesMeJql =
      '(assignee = currentUser() OR reporter = currentUser()) '
      'AND resolution = EMPTY ORDER BY updated DESC';

  static const createdJql =
      'reporter = currentUser() AND resolution = EMPTY ORDER BY updated DESC';

  static String teamJql(List<TeamMember> team) {
    final ids = team
        .where((m) => m.jiraId.isNotEmpty)
        .map((m) => '"${m.jiraId}"')
        .join(', ');
    if (ids.isEmpty) {
      return 'assignee = currentUser() AND resolution = EMPTY ORDER BY updated DESC';
    }
    return 'assignee in ($ids) AND resolution = EMPTY ORDER BY updated DESC';
  }
}
