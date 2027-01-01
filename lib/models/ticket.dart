import 'package:intl/intl.dart';
import 'package:triage/models/board_status.dart';

class TicketComment {
  final String author;
  final bool isMine;
  final DateTime createdAt;
  final String text;

  const TicketComment({
    required this.author,
    required this.isMine,
    required this.createdAt,
    required this.text,
  });

  Map<String, dynamic> toJson() => {
        'author': author,
        'mine': isMine,
        'at': createdAt.toIso8601String(),
        'text': text,
      };

  factory TicketComment.fromJson(Map<String, dynamic> j) => TicketComment(
        author: j['author'] ?? '',
        isMine: j['mine'] ?? false,
        createdAt: DateTime.parse(j['at']),
        text: j['text'] ?? '',
      );

  /// Reads Jira's comment list, oldest first. Comments posted by apps
  /// (automation, integrations) are left out.
  static List<TicketComment> listFromJira(
    List<dynamic> raw, {
    String? myAccountId,
    String? myEmail,
  }) {
    final result = <TicketComment>[];
    for (final c in raw.whereType<Map<String, dynamic>>()) {
      final author = c['author'] as Map<String, dynamic>? ?? {};
      final at = DateTime.tryParse((c['created'] ?? '').toString());
      if (at == null || author['accountType'] == 'app') continue;
      final email = author['emailAddress']?.toString().toLowerCase();
      result.add(TicketComment(
        author: (author['displayName'] ?? '').toString(),
        isMine: (myAccountId != null && author['accountId'] == myAccountId) ||
            (email != null && email == myEmail?.toLowerCase()),
        createdAt: at.toLocal(),
        text: jiraText(c['body']),
      ));
    }
    return result..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
}

/// Plain text of a Jira rich-text (ADF) node.
String jiraText(dynamic node) {
  if (node == null) return '';
  if (node is String) return node;
  final buffer = StringBuffer();
  void walk(dynamic n) {
    if (n is Map) {
      if (n['text'] is String) buffer.write(n['text']);
      if (n['type'] == 'mention') buffer.write(n['attrs']?['text'] ?? '');
      if (n['content'] is List) {
        for (final c in n['content']) {
          walk(c);
        }
        if (n['type'] == 'paragraph') buffer.write('\n');
      }
    } else if (n is List) {
      for (final c in n) {
        walk(c);
      }
    }
  }

  walk(node);
  return buffer.toString().trim();
}

/// "5m", "3h", "2d", or a date once it is a week old.
/// Time since [at] in at most three characters: "5m", "3h", "12d", "20w", "1y".
String compactAge(DateTime? at) {
  if (at == null) return '';
  final t = DateTime.now().difference(at);
  if (t.inDays >= 365) return '${t.inDays ~/ 365}y';
  if (t.inDays >= 100) return '${t.inDays ~/ 7}w';
  if (t.inDays >= 1) return '${t.inDays}d';
  if (t.inHours >= 1) return '${t.inHours}h';
  return '${t.inMinutes}m';
}

String shortAgo(DateTime? at) {
  if (at == null) return '';
  final diff = DateTime.now().difference(at);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return DateFormat('MMM d').format(at);
}

class Ticket {
  final String key;
  final String summary;
  final String description;
  final String status;

  /// Jira's category for [status]: "new", "indeterminate" or "done".
  final String statusCategory;
  final String priority;
  final String issueType;
  final String projectKey;
  final String projectName;
  final String? assigneeName;
  final String? assigneeEmail;
  final String? assigneeId;
  final bool assignedToMe;
  final DateTime? updated;
  final DateTime? statusChangedAt;
  final List<TicketComment> comments;

  final bool isEstimateRequest;
  int manualOrder;

  Ticket({
    required this.key,
    required this.summary,
    required this.description,
    required this.status,
    this.statusCategory = '',
    required this.priority,
    required this.issueType,
    required this.projectKey,
    required this.projectName,
    this.assigneeName,
    this.assigneeEmail,
    this.assigneeId,
    this.assignedToMe = false,
    this.updated,
    this.statusChangedAt,
    this.comments = const [],
    this.isEstimateRequest = false,
    this.manualOrder = 0,
  });

  factory Ticket.fromJson(
    Map<String, dynamic> json, {
    bool isEstimateRequest = false,
    List<TicketComment> comments = const [],
    String? myAccountId,
    String? myEmail,
  }) {
    final fields = (json['fields'] ?? <String, dynamic>{}) as Map<String, dynamic>;

    DateTime? parse(dynamic s) =>
        (s is String && s.isNotEmpty) ? DateTime.tryParse(s)?.toLocal() : null;

    final statusChanged =
        parse(fields['statuscategorychangedate']) ?? parse(fields['updated']);

    final project = (fields['project'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    final assignee = fields['assignee'] as Map<String, dynamic>?;

    final email = assignee?['emailAddress']?.toString();

    return Ticket(
      key: json['key'] ?? '',
      summary: fields['summary'] ?? '(no summary)',
      description: jiraText(fields['description']),
      status: (fields['status']?['name'] ?? 'Unknown').toString(),
      statusCategory:
          (fields['status']?['statusCategory']?['key'] ?? '').toString(),
      priority: (fields['priority']?['name'] ?? 'None').toString(),
      issueType: (fields['issuetype']?['name'] ?? '').toString(),
      projectKey: (project['key'] ?? '').toString(),
      projectName: (project['name'] ?? '').toString(),
      assigneeName: assignee?['displayName']?.toString(),
      assigneeEmail: email,
      assigneeId: assignee?['accountId']?.toString(),
      assignedToMe:
          (myAccountId != null && assignee?['accountId'] == myAccountId) ||
              (email != null && email.toLowerCase() == myEmail?.toLowerCase()),
      updated: parse(fields['updated']),
      statusChangedAt: statusChanged,
      comments: comments,
      isEstimateRequest: isEstimateRequest,
    );
  }

  Ticket withStatus(BoardStatus to) => Ticket(
        key: key,
        summary: summary,
        description: description,
        status: to.name,
        statusCategory: to.category,
        priority: priority,
        issueType: issueType,
        projectKey: projectKey,
        projectName: projectName,
        assigneeName: assigneeName,
        assigneeEmail: assigneeEmail,
        assigneeId: assigneeId,
        assignedToMe: assignedToMe,
        updated: DateTime.now(),
        statusChangedAt: DateTime.now(),
        comments: comments,
        isEstimateRequest: isEstimateRequest,
        manualOrder: manualOrder,
      );

  /// Comments from others after my last one and after [seenAt].
  List<TicketComment> newComments(DateTime? seenAt) {
    final result = <TicketComment>[];
    for (final c in comments) {
      if (c.isMine) {
        result.clear();
      } else if (seenAt == null || c.createdAt.isAfter(seenAt)) {
        result.add(c);
      }
    }
    return result;
  }

  static const _priorityRank = {
    'Highest': 0,
    'High': 1,
    'Medium': 2,
    'Low': 3,
    'Lowest': 4,
    'None': 5,
  };

  int get priorityRank => _priorityRank[priority] ?? 5;

  Duration? get timeInStatus =>
      statusChangedAt == null ? null : DateTime.now().difference(statusChangedAt!);

  int get calendarDaysInStatus => timeInStatus == null ? 0 : timeInStatus!.inHours ~/ 24;

  int get businessDaysInStatus {
    if (statusChangedAt == null) return 0;
    var count = 0;
    var d = DateTime(statusChangedAt!.year, statusChangedAt!.month, statusChangedAt!.day);
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    while (d.isBefore(end)) {
      if (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday) count++;
      d = d.add(const Duration(days: 1));
    }
    return count;
  }

  String get ageLabel => compactAge(statusChangedAt);

  String get updatedLabel => shortAgo(updated);

  String get assigneeInitials {
    final name = assigneeName;
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}
