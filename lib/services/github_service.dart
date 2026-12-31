import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:triage/models/pull_request.dart';

enum GithubError { none, auth, network, server }

class PullRequestResult {
  final String login;
  final List<PullRequest> pullRequests;
  final GithubError error;

  /// True when a list was longer than one page, so some are not shown.
  final bool truncated;

  const PullRequestResult({
    this.login = '',
    this.pullRequests = const [],
    this.error = GithubError.none,
    this.truncated = false,
  });

  bool get ok => error == GithubError.none;
}

/// Reads open pull requests from GitHub. Sends queries only, never mutations.
class GithubService {
  final http.Client _client;
  GithubService({http.Client? client}) : _client = client ?? http.Client();

  static final _endpoint = Uri.https('api.github.com', '/graphql');

  static const _query = r'''
query($mine: String!, $requested: String!, $reviewed: String!) {
  viewer { login }
  mine: search(query: $mine, type: ISSUE, first: 50) { ...Page }
  requested: search(query: $requested, type: ISSUE, first: 50) { ...Page }
  reviewed: search(query: $reviewed, type: ISSUE, first: 50) { ...Page }
}
fragment Page on SearchResultItemConnection {
  issueCount
  nodes { ...Pr }
}
fragment Pr on PullRequest {
  number title url isDraft updatedAt headRefName baseRefName
  additions deletions changedFiles mergeable reviewDecision
  repository { nameWithOwner }
  author { login }
  latestReviews(first: 20) { nodes { submittedAt author { login } } }
  comments(last: 20) { nodes { createdAt bodyText author { __typename login } } }
  reviewThreads(last: 30) {
    nodes {
      isResolved
      comments(last: 10) { nodes { createdAt bodyText author { __typename login } } }
    }
  }
  commits(last: 1) { nodes { commit { committedDate statusCheckRollup { state } } } }
}
''';

  static const _open = 'is:pr is:open archived:false sort:updated-desc';

  Future<PullRequestResult> fetch(String token) async {
    try {
      final res = await _client
          .post(
            _endpoint,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'query': _query,
              'variables': {
                'mine': '$_open author:@me',
                'requested': '$_open review-requested:@me',
                'reviewed': '$_open reviewed-by:@me -author:@me',
              },
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 401) {
        return const PullRequestResult(error: GithubError.auth);
      }
      if (res.statusCode != 200) {
        debugPrint('[GitHub] status ${res.statusCode}');
        return const PullRequestResult(error: GithubError.server);
      }
      // A token that can't read one field still gets the rest, next to an
      // "errors" list, so only a missing viewer counts as a failure.
      final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
      final data = body['data'] as Map? ?? {};
      final login = data['viewer']?['login'];
      if (login is! String) {
        return const PullRequestResult(error: GithubError.server);
      }

      // The first role wins: being asked again outranks an earlier review.
      final byId = <String, PullRequest>{};
      var truncated = false;
      void take(String name, PrRole role) {
        final page = data[name];
        if (page is! Map) return;
        final nodes = page['nodes'] as List? ?? [];
        if ((page['issueCount'] ?? 0) > nodes.length) truncated = true;
        for (final n in nodes.whereType<Map<String, dynamic>>()) {
          if (n['number'] == null) continue;
          final pr = PullRequest.fromJson(n, role: role, me: login);
          byId.putIfAbsent(pr.id, () => pr);
        }
      }

      take('requested', PrRole.reviewRequested);
      take('mine', PrRole.author);
      take('reviewed', PrRole.reviewed);
      return PullRequestResult(
        login: login,
        pullRequests: byId.values.toList(),
        truncated: truncated,
      );
    } on FormatException {
      return const PullRequestResult(error: GithubError.server);
    } catch (e) {
      debugPrint('[GitHub] exception: ${e.runtimeType}');
      return const PullRequestResult(error: GithubError.network);
    }
  }
}
