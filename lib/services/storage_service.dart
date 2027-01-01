import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/models/ticket.dart';

class StorageService {
  static const _kToken = 'jira_token';
  static const _kSettings = 'app_settings';
  static const _kManualOrder = 'manual_order';
  static const _kCache = 'ticket_cache';
  static const _kSeenKeys = 'seen_keys';
  static const _kSeenActivity = 'seen_activity';
  static const _kTurnLog = 'turn_log';
  static const _kBoardStatuses = 'board_statuses';
  static const _kGithub = 'github_accounts';

  final _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    // The login keychain works in an ad-hoc-signed (unpaid) build; the data
    // protection keychain needs a provisioning profile, which release
    // builds don't have.
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  Future<void> saveToken(String token) => _secure.write(key: _kToken, value: token);
  Future<String?> readToken() => _secure.read(key: _kToken);
  Future<void> clearToken() => _secure.delete(key: _kToken);

  /// GitHub tokens by login, kept in the keychain like the Jira token.
  Future<void> saveGithubAccounts(Map<String, String> tokens) => tokens.isEmpty
      ? _secure.delete(key: _kGithub)
      : _secure.write(key: _kGithub, value: jsonEncode(tokens));

  Future<Map<String, String>> loadGithubAccounts() async {
    final raw = await _secure.read(key: _kGithub);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, String>();
    } catch (_) {
      return {};
    }
  }

  /// Board statuses by project key.
  Future<void> saveBoardStatuses(Map<String, List<BoardStatus>> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kBoardStatuses,
        jsonEncode(all.map(
            (k, v) => MapEntry(k, v.map((s) => s.toJson()).toList()))));
  }

  Future<Map<String, List<BoardStatus>>> loadBoardStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kBoardStatuses);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(
          k,
          (v as List)
              .map((s) => BoardStatus.fromJson(s as Map<String, dynamic>))
              .toList()));
    } catch (_) {
      return {};
    }
  }

  /// When I last opened a ticket (by key) or pull request (by repo#number).
  Future<void> saveSeenActivity(Map<String, DateTime> seen) =>
      _saveTimes(_kSeenActivity, seen);

  Future<Map<String, DateTime>> loadSeenActivity() =>
      _loadTimes(_kSeenActivity);

  Future<void> saveTurnLog(Map<String, DateTime> log) =>
      _saveTimes(_kTurnLog, log);

  Future<Map<String, DateTime>> loadTurnLog() => _loadTimes(_kTurnLog);

  Future<void> _saveTimes(String key, Map<String, DateTime> times) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key,
        jsonEncode(times.map((k, v) => MapEntry(k, v.toIso8601String()))));
  }

  Future<Map<String, DateTime>> _loadTimes(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, DateTime.parse(v as String)));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveSettings(AppSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSettings, s.toRawJson());
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSettings);
    if (raw == null) return AppSettings();
    try {
      return AppSettings.fromRawJson(raw);
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> saveManualOrder(Map<String, int> order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kManualOrder, jsonEncode(order));
  }

  Future<Map<String, int>> loadManualOrder() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kManualOrder);
    if (raw == null) return {};
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return m.map((k, v) => MapEntry(k, v as int));
  }

  Future<void> saveCache(List<Ticket> tickets) async {
    final prefs = await SharedPreferences.getInstance();
    final list = tickets
        .map((t) => {
              'key': t.key,
              'summary': t.summary,
              'description': t.description,
              'status': t.status,
              'statusCategory': t.statusCategory,
              'priority': t.priority,
              'issueType': t.issueType,
              'projectKey': t.projectKey,
              'projectName': t.projectName,
              'assigneeName': t.assigneeName,
              'assigneeEmail': t.assigneeEmail,
              'assigneeId': t.assigneeId,
              'updated': t.updated?.toIso8601String(),
              'statusChangedAt': t.statusChangedAt?.toIso8601String(),
              'comments': t.comments.map((c) => c.toJson()).toList(),
              'isEstimateRequest': t.isEstimateRequest,
            })
        .toList();
    await prefs.setString(_kCache, jsonEncode(list));
  }

  Future<List<Ticket>> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kCache);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return Ticket(
        key: m['key'],
        summary: m['summary'] ?? '',
        description: m['description'] ?? '',
        status: m['status'] ?? 'Unknown',
        statusCategory: m['statusCategory'] ?? '',
        priority: m['priority'] ?? 'None',
        issueType: m['issueType'] ?? '',
        projectKey: m['projectKey'] ?? '',
        projectName: m['projectName'] ?? '',
        assigneeName: m['assigneeName'],
        assigneeEmail: m['assigneeEmail'],
        assigneeId: m['assigneeId'],
        updated: m['updated'] != null ? DateTime.tryParse(m['updated']) : null,
        statusChangedAt:
            m['statusChangedAt'] != null ? DateTime.tryParse(m['statusChangedAt']) : null,
        comments: (m['comments'] as List? ?? [])
            .map((c) => TicketComment.fromJson(c as Map<String, dynamic>))
            .toList(),
        isEstimateRequest: m['isEstimateRequest'] ?? false,
      );
    }).toList();
  }

  Future<Set<String>> loadSeenKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_kSeenKeys) ?? []).toSet();
  }

  Future<void> saveSeenKeys(Set<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kSeenKeys, keys.toList());
  }
}
