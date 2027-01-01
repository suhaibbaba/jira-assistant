import 'dart:convert';
import 'package:triage/models/board_status.dart';

class JiraCredentials {
  final String domain;
  final String email;
  final String token;

  const JiraCredentials({required this.domain, required this.email, required this.token});

  String get cleanDomain =>
      domain.replaceAll(RegExp(r'^https?://'), '').replaceAll(RegExp(r'/+$'), '');

  String browseUrl(String key) => 'https://$cleanDomain/browse/$key';
}

class StatusAgingRule {
  final String status;
  bool alertEnabled;
  int thresholdDays;

  StatusAgingRule({
    required this.status,
    required this.alertEnabled,
    required this.thresholdDays,
  });

  Map<String, dynamic> toJson() =>
      {'status': status, 'enabled': alertEnabled, 'days': thresholdDays};

  factory StatusAgingRule.fromJson(Map<String, dynamic> j) => StatusAgingRule(
        status: j['status'],
        alertEnabled: j['enabled'] ?? false,
        thresholdDays: j['days'] ?? 2,
      );
}

class TeamMember {
  final String name;
  final String? accountId;

  /// Only on members added before they were picked from Jira.
  final String email;
  bool visible;

  TeamMember(
      {required this.name, this.accountId, this.email = '', this.visible = true});

  /// What Jira's search knows them by.
  String get jiraId => accountId ?? email;

  bool isAssignee({String? accountId, String? email}) =>
      this.accountId != null
          ? this.accountId == accountId
          : this.email.isNotEmpty &&
              this.email.toLowerCase() == email?.toLowerCase();

  Map<String, dynamic> toJson() => {
        'name': name,
        if (accountId != null) 'accountId': accountId,
        if (email.isNotEmpty) 'email': email,
        'visible': visible,
      };
  factory TeamMember.fromJson(Map<String, dynamic> j) => TeamMember(
      name: j['name'] ?? '',
      accountId: j['accountId'],
      email: j['email'] ?? '',
      visible: j['visible'] ?? true);
}

/// How tall the rows of the lists are.
enum RowDensity { compact, comfortable }

class AppSettings {
  String domain;
  String email;
  String jql;

  int syncIntervalMinutes;
  bool agingUsesBusinessDays;
  String morningDigestTime;
  bool morningDigestEnabled;

  int estimateReminderHours;

  List<StatusAgingRule> agingRules;
  List<TeamMember> team;
  Set<String> hiddenProjectKeys;

  /// Statuses switched on or off by hand; see [isStatusVisible].
  Map<String, bool> statusVisible;

  /// Tell me with a system notification when something becomes my turn.
  bool notifications;

  /// "system", "light" or "dark".
  String themeMode;

  RowDensity density;

  /// The lists closed by hand, by group id.
  Set<String> collapsedGroups;

  /// My name in Jira, as last read.
  String userName;

  /// Where to open Claude Code: Jira project key or GitHub repo → a GitHub
  /// "owner/name" or a folder path.
  Map<String, String> claudeTargets;

  AppSettings({
    this.domain = '',
    this.email = '',
    this.jql = '',
    this.syncIntervalMinutes = 15,
    this.agingUsesBusinessDays = true,
    this.morningDigestTime = '08:30',
    this.morningDigestEnabled = true,
    this.estimateReminderHours = 4,
    List<StatusAgingRule>? agingRules,
    List<TeamMember>? team,
    Set<String>? hiddenProjectKeys,
    this.notifications = true,
    this.themeMode = 'system',
    this.density = RowDensity.compact,
    Set<String>? collapsedGroups,
    this.userName = '',
    Map<String, bool>? statusVisible,
    Map<String, String>? claudeTargets,
  })  : agingRules = agingRules ?? _defaultAgingRules(),
        team = team ?? [],
        hiddenProjectKeys = hiddenProjectKeys ?? {},
        claudeTargets = claudeTargets ?? {},
        collapsedGroups = collapsedGroups ?? {},
        statusVisible = statusVisible ?? {};

  /// Everything shows unless switched off, except finished work.
  bool isStatusVisible(String status, String category) =>
      statusVisible[status] ?? category != 'done';

  /// The alert rule for [status]. Without one, work nobody has started alerts
  /// after a day and the rest does not.
  StatusAgingRule agingRuleFor(BoardStatus status) =>
      agingRules.where((r) => r.status == status.name).firstOrNull ??
      StatusAgingRule(
        status: status.name,
        alertEnabled: status.category == 'new',
        thresholdDays: status.category == 'new' ? 1 : 2,
      );

  /// Versions up to 1.7.3 stored a list of the visible ones out of five names.
  static Map<String, bool> _fromVisibleList(List<dynamic> visible) => {
        for (final r in _defaultAgingRules())
          if (!visible.contains(r.status)) r.status: false,
      };

  static List<StatusAgingRule> _defaultAgingRules() => [
        StatusAgingRule(status: 'New', alertEnabled: true, thresholdDays: 1),
        StatusAgingRule(status: 'Blocked', alertEnabled: true, thresholdDays: 2),
        StatusAgingRule(status: 'Need Clarification', alertEnabled: true, thresholdDays: 2),
        StatusAgingRule(status: 'In Progress', alertEnabled: false, thresholdDays: 0),
        StatusAgingRule(status: 'Review', alertEnabled: false, thresholdDays: 0),
      ];

  String toRawJson() => jsonEncode({
        'domain': domain,
        'email': email,
        'jql': jql,
        'sync': syncIntervalMinutes,
        'business': agingUsesBusinessDays,
        'digestTime': morningDigestTime,
        'digestOn': morningDigestEnabled,
        'estHours': estimateReminderHours,
        'aging': agingRules.map((r) => r.toJson()).toList(),
        'team': team.map((m) => m.toJson()).toList(),
        'hidden': hiddenProjectKeys.toList(),
        'statusVisible': statusVisible,
        'notifications': notifications,
        'theme': themeMode,
        'density': density.name,
        'collapsed': collapsedGroups.toList(),
        'userName': userName,
        'claudeTargets': claudeTargets,
      });

  factory AppSettings.fromRawJson(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return AppSettings(
      domain: j['domain'] ?? '',
      email: j['email'] ?? '',
      jql: j['jql'] ?? '',
      syncIntervalMinutes: j['sync'] ?? 15,
      agingUsesBusinessDays: j['business'] ?? true,
      morningDigestTime: j['digestTime'] ?? '08:30',
      morningDigestEnabled: j['digestOn'] ?? true,
      estimateReminderHours: j['estHours'] ?? 4,
      agingRules: (j['aging'] as List?)
              ?.map((e) => StatusAgingRule.fromJson(e))
              .toList() ??
          _defaultAgingRules(),
      team: (j['team'] as List?)?.map((e) => TeamMember.fromJson(e)).toList() ?? [],
      hiddenProjectKeys: ((j['hidden'] as List?)?.cast<String>() ?? []).toSet(),
      statusVisible: (j['statusVisible'] as Map?)?.cast<String, bool>() ??
          (j['statuses'] is List ? _fromVisibleList(j['statuses']) : {}),
      notifications: j['notifications'] ?? true,
      themeMode: j['theme'] ?? 'system',
      density: RowDensity.values.asNameMap()[j['density']] ?? RowDensity.compact,
      collapsedGroups: (j['collapsed'] as List?)?.cast<String>().toSet(),
      userName: j['userName'] ?? '',
      claudeTargets: (j['claudeTargets'] as Map?)?.cast<String, String>() ?? {},
    );
  }
}
