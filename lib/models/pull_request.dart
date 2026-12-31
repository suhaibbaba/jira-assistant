import 'package:triage/models/ticket.dart';

/// Why a pull request is on my list.
enum PrRole { reviewRequested, author, reviewed }

/// What is going on with a pull request, from my point of view.
enum PrFlag {
  reviewRequested,
  changesRequested,
  openThreads,
  newComments,
  checksFailing,
  conflicts,
  updatedSinceReview,
  readyToMerge,
}

class PrComment {
  final String author;
  final bool isBot;
  final DateTime createdAt;
  final String text;

  const PrComment({
    required this.author,
    required this.isBot,
    required this.createdAt,
    required this.text,
  });

  static PrComment? fromJson(dynamic json) {
    if (json is! Map) return null;
    final created = _date(json['createdAt']);
    if (created == null) return null;
    return PrComment(
      author: (json['author']?['login'] ?? 'ghost').toString(),
      isBot: json['author']?['__typename'] == 'Bot',
      createdAt: created,
      text: (json['bodyText'] ?? '').toString().trim(),
    );
  }
}

/// An unresolved review conversation; [comments] is oldest first.
class PrThread {
  final List<PrComment> comments;
  const PrThread(this.comments);
}

class PullRequest {
  final PrRole role;

  /// The GitHub login this pull request was loaded with.
  final String me;

  final String repo;
  final int number;
  final String title;
  final String url;
  final String author;
  final String branch;
  final String baseBranch;
  final bool isDraft;
  final int additions;
  final int deletions;
  final int changedFiles;
  final DateTime? updatedAt;
  final DateTime? lastCommitAt;
  final DateTime? myReviewAt;
  final String reviewDecision;
  final String checksState;
  final bool hasConflicts;
  final List<PrComment> comments;
  final List<PrThread> openThreads;

  const PullRequest({
    required this.role,
    required this.me,
    required this.repo,
    required this.number,
    required this.title,
    required this.url,
    required this.author,
    required this.branch,
    required this.baseBranch,
    this.isDraft = false,
    this.additions = 0,
    this.deletions = 0,
    this.changedFiles = 0,
    this.updatedAt,
    this.lastCommitAt,
    this.myReviewAt,
    this.reviewDecision = '',
    this.checksState = '',
    this.hasConflicts = false,
    this.comments = const [],
    this.openThreads = const [],
  });

  factory PullRequest.fromJson(
    Map<String, dynamic> j, {
    required PrRole role,
    required String me,
  }) {
    DateTime? myReviewAt;
    for (final r in _nodes(j['latestReviews'])) {
      if (r['author']?['login'] == me) myReviewAt = _date(r['submittedAt']);
    }
    final commits = _nodes(j['commits']);
    final commit = commits.isEmpty ? null : commits.last['commit'];

    return PullRequest(
      role: role,
      me: me,
      repo: (j['repository']?['nameWithOwner'] ?? '').toString(),
      number: j['number'] ?? 0,
      title: (j['title'] ?? '').toString(),
      url: (j['url'] ?? '').toString(),
      author: (j['author']?['login'] ?? 'ghost').toString(),
      branch: (j['headRefName'] ?? '').toString(),
      baseBranch: (j['baseRefName'] ?? '').toString(),
      isDraft: j['isDraft'] ?? false,
      additions: j['additions'] ?? 0,
      deletions: j['deletions'] ?? 0,
      changedFiles: j['changedFiles'] ?? 0,
      updatedAt: _date(j['updatedAt']),
      lastCommitAt: _date(commit?['committedDate']),
      myReviewAt: myReviewAt,
      reviewDecision: (j['reviewDecision'] ?? '').toString(),
      checksState: (commit?['statusCheckRollup']?['state'] ?? '').toString(),
      hasConflicts: j['mergeable'] == 'CONFLICTING',
      comments: _comments(j['comments']),
      openThreads: [
        for (final t in _nodes(j['reviewThreads']))
          if (t['isResolved'] != true) PrThread(_comments(t['comments'])),
      ],
    );
  }

  String get id => '$repo#$number';

  static final _ticketKey = RegExp(r'(?<![A-Z0-9])[A-Z][A-Z0-9]+-[1-9]\d*');

  /// Jira keys named by the branch or, when it has none, by the title.
  Set<String> get ticketKeys {
    Set<String> find(String s) =>
        _ticketKey.allMatches(s).map((m) => m.group(0)!).toSet();
    final fromBranch = find(branch);
    return fromBranch.isNotEmpty ? fromBranch : find(title);
  }

  /// Conversations where the last word is someone else's. On other people's
  /// pull requests only the ones I took part in count.
  List<PrThread> get threadsWaitingForMe => openThreads.where((t) {
        if (t.comments.isEmpty || t.comments.last.author == me) return false;
        return role == PrRole.author || t.comments.any((c) => c.author == me);
      }).toList();

  /// Comments from people (not bots) after my last one and after [seenAt].
  List<PrComment> newComments(DateTime? seenAt) {
    final result = <PrComment>[];
    for (final c in comments) {
      if (c.author == me) {
        result.clear();
      } else if (!c.isBot && (seenAt == null || c.createdAt.isAfter(seenAt))) {
        result.add(c);
      }
    }
    return result;
  }

  bool get checksFailing => checksState == 'FAILURE' || checksState == 'ERROR';
  bool get checksRunning => checksState == 'PENDING' || checksState == 'EXPECTED';

  Set<PrFlag> flags({DateTime? seenAt}) {
    final threads = threadsWaitingForMe.isNotEmpty;
    final fresh = newComments(seenAt).isNotEmpty;
    switch (role) {
      case PrRole.reviewRequested:
        return {
          PrFlag.reviewRequested,
          if (threads) PrFlag.openThreads,
          if (fresh) PrFlag.newComments,
        };
      case PrRole.reviewed:
        return {
          if (myReviewAt != null &&
              lastCommitAt != null &&
              lastCommitAt!.isAfter(myReviewAt!))
            PrFlag.updatedSinceReview,
          if (threads) PrFlag.openThreads,
          if (fresh) PrFlag.newComments,
        };
      case PrRole.author:
        return {
          if (reviewDecision == 'CHANGES_REQUESTED') PrFlag.changesRequested,
          if (threads) PrFlag.openThreads,
          if (fresh) PrFlag.newComments,
          if (checksFailing) PrFlag.checksFailing,
          if (hasConflicts) PrFlag.conflicts,
          if (reviewDecision == 'APPROVED' &&
              !isDraft &&
              !hasConflicts &&
              !checksFailing &&
              !checksRunning &&
              openThreads.isEmpty)
            PrFlag.readyToMerge,
        };
    }
  }

  /// The most recent thing someone else said that I have not answered.
  PrComment? latestWaitingComment(DateTime? seenAt) {
    final all = [
      ...newComments(seenAt),
      for (final t in threadsWaitingForMe) t.comments.last,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return all.isEmpty ? null : all.last;
  }

  String get updatedLabel => shortAgo(updatedAt);
}

DateTime? _date(dynamic s) =>
    s is String ? DateTime.tryParse(s)?.toLocal() : null;

List<Map<String, dynamic>> _nodes(dynamic connection) =>
    ((connection is Map ? connection['nodes'] : null) as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

List<PrComment> _comments(dynamic connection) => _nodes(connection)
    .map(PrComment.fromJson)
    .whereType<PrComment>()
    .toList()
  ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
