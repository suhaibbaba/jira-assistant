import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:http/http.dart' as http;

import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/needs_you.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/models/person.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/models/attention_item.dart';
import 'package:triage/models/time_log.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/services/github_service.dart';
import 'package:triage/services/jira_service.dart';
import 'package:triage/services/notification_service.dart';
import 'package:triage/services/storage_service.dart';
import 'package:triage/services/update_service.dart';

enum ViewScope { mine, created, team }

enum MainView { needsYou, tickets, pullRequests }

enum ConnState { unconfigured, ok, offline, authError }

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final UpdateService _updates = UpdateService();
  final GithubService _github;

  final http.Client? _jiraClient;

  final NotificationService _notifications;

  AppState({
    GithubService? github,
    http.Client? jiraClient,
    NotificationService? notifications,
  })  : _github = github ?? GithubService(),
        _notifications = notifications ?? NotificationService(),
        _jiraClient = jiraClient {
    _notifications.onOpen = () => setView(MainView.needsYou);
  }

  AppSettings settings = AppSettings();
  JiraCredentials? _creds;
  JiraService? _jira;

  List<Ticket> _tickets = [];

  /// Open tickets I am assigned to or reported, whatever [scope] shows.
  List<Ticket> _involvingMe = [];
  TurnLog _turnLog = TurnLog();
  Map<String, int> _manualOrder = {};
  Set<String> _seenKeys = {};

  final AttentionStore attention = AttentionStore();
  final TimeTracker tracker = TimeTracker();

  Map<String, List<BoardStatus>> _boardStatuses = {};
  final Set<String> _boardsLoaded = {};
  bool _syncAgain = false;
  Future<List<Person>?>? _people;

  /// When I last opened a ticket or pull request; older comments are not new.
  Map<String, DateTime> _seenActivity = {};

  MainView view = MainView.tickets;

  /// What is typed in the search field; it narrows down every list.
  String search = '';
  Map<String, String> _githubTokens = {};
  Map<String, PullRequestResult> _pullRequests = {};
  bool isSyncingPullRequests = false;

  ViewScope scope = ViewScope.mine;
  ConnState conn = ConnState.unconfigured;
  String? statusMessage;
  DateTime? lastSyncedAt;
  bool isSyncing = false;

  bool newBannerDismissed = false;

  UpdateInfo? availableUpdate;
  String? _downloadedUpdatePath;
  bool isInstallingUpdate = false;
  bool isDownloadingUpdate = false;
  Timer? _updateTimer;

  Timer? _pollTimer;
  Timer? _retryTimer;
  int _retryAttempt = 0;

  bool get isConfigured => _creds != null;

  Future<void> bootstrap() async {
    settings = await _storage.loadSettings();
    _manualOrder = await _storage.loadManualOrder();
    _seenKeys = await _storage.loadSeenKeys();
    _tickets = await _storage.loadCache();
    _seenActivity = await _storage.loadSeenActivity();
    _turnLog = TurnLog(await _storage.loadTurnLog());
    _githubTokens = await _storage.loadGithubAccounts();
    _boardStatuses = await _storage.loadBoardStatuses();
    await attention.load();
    await tracker.load();

    final token = await _storage.readToken();
    if (settings.domain.isNotEmpty &&
        settings.email.isNotEmpty &&
        token != null) {
      _setCreds(JiraCredentials(
          domain: settings.domain, email: settings.email, token: token));
      conn = _tickets.isEmpty ? ConnState.unconfigured : ConnState.ok;
      _startPolling();
      // ignore: unawaited_futures
      sync();
    } else {
      conn = ConnState.unconfigured;
    }
    notifyListeners();

    // ignore: unawaited_futures
    _checkForUpdate();
  }

  Future<void> _checkForUpdate() async {
    _updateTimer ??=
        Timer.periodic(const Duration(hours: 6), (_) => _checkForUpdate());
    if (isInstallingUpdate) return;
    final info = await _updates.checkForUpdate();
    if (info == null) return;
    final isNew = availableUpdate?.version != info.version;
    availableUpdate = info;
    if (isNew) _downloadedUpdatePath = null;
    notifyListeners();
    if (UpdateService.canAutoInstall &&
        info.assetUrl != null &&
        _downloadedUpdatePath == null &&
        !isDownloadingUpdate) {
      isDownloadingUpdate = true;
      notifyListeners();
      _downloadedUpdatePath = await _updates.download(info);
      isDownloadingUpdate = false;
      notifyListeners();
    }
  }

  /// True once the Windows installer is downloaded and ready to run.
  bool get isUpdateReady => _downloadedUpdatePath != null;

  Future<void> dismissUpdate() async {
    final info = availableUpdate;
    if (info == null) return;
    availableUpdate = null;
    _downloadedUpdatePath = null;
    notifyListeners();
    await _updates.dismiss(info.version);
  }

  /// Windows: installs the downloaded update and restarts the app.
  /// macOS: downloads the new .dmg in the browser.
  Future<void> installUpdate() async {
    final info = availableUpdate;
    if (info == null || isInstallingUpdate) return;
    isInstallingUpdate = true;
    notifyListeners();
    try {
      await _updates.install(info, downloadedPath: _downloadedUpdatePath);
    } finally {
      isInstallingUpdate = false;
      notifyListeners();
    }
  }

  void _setCreds(JiraCredentials c) {
    _creds = c;
    _jira = JiraService(c, client: _jiraClient);
    _boardsLoaded.clear();
    _people = null;
  }

  JiraCredentials? get creds => _creds;

  Future<void> connect(String domain, String email, String token) async {
    settings.domain = domain;
    settings.email = email;
    await _storage.saveToken(token);
    await _storage.saveSettings(settings);
    _setCreds(JiraCredentials(domain: domain, email: email, token: token));
    _startPolling();
    await sync();
  }

  Future<void> signOut() async {
    await _storage.clearToken();
    await _storage.saveGithubAccounts({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    settings = AppSettings();
    await attention.clearAll();
    _creds = null;
    _jira = null;
    _people = null;
    _tickets = [];
    _involvingMe = [];
    _turnLog = TurnLog();
    _manualOrder = {};
    _seenKeys = {};
    _seenActivity = {};
    _githubTokens = {};
    _pullRequests = {};
    _boardStatuses = {};
    view = MainView.tickets;
    search = '';
    conn = ConnState.unconfigured;
    statusMessage = null;
    lastSyncedAt = null;
    newBannerDismissed = false;
    _pollTimer?.cancel();
    _retryTimer?.cancel();
    notifyListeners();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      Duration(minutes: settings.syncIntervalMinutes),
      (_) => sync(),
    );
  }

  void restartPolling() => _startPolling();

  Future<void> sync() async {
    // ignore: unawaited_futures
    syncPullRequests();
    if (_jira == null) return;
    if (isSyncing) {
      // What is on its way may already be out of date; load once more after it.
      _syncAgain = true;
      return;
    }
    _syncAgain = false;
    final syncedScope = scope;
    isSyncing = true;
    notifyListeners();

    final jql = switch (syncedScope) {
      ViewScope.mine => JiraService.myJql(settings.jql),
      ViewScope.created => JiraService.createdJql,
      ViewScope.team => JiraService.teamJql(settings.team),
    };

    final jira = _jira!;
    final [result, involvingMe] = await Future.wait(
        [jira.search(jql), jira.search(JiraService.involvesMeJql)]);

    isSyncing = false;
    if (_jira == null) return;
    if (jira.myName case final name? when name != settings.userName) {
      settings.userName = name;
      // ignore: unawaited_futures
      _storage.saveSettings(settings);
    }
    if (involvingMe.ok && _jira == jira) {
      _involvingMe = involvingMe.tickets;
      _tellTurns('jira', _ticketTurns());
    }
    if (scope != syncedScope || _syncAgain) return sync();

    if (result.ok) {
      _onSyncSuccess(result.tickets);
    } else {
      _onSyncFailure(result);
    }
    notifyListeners();
  }

  /// Reads each project's board once per run; the last answer is kept.
  Future<void> _loadBoardStatuses() async {
    final jira = _jira;
    if (jira == null) return;
    final projects = _tickets
        .map((t) => t.projectKey)
        .where((k) => k.isNotEmpty && !_boardsLoaded.contains(k))
        .toSet();
    if (projects.isEmpty) return;
    _boardsLoaded.addAll(projects);
    await Future.wait(projects.map((key) async {
      final statuses = await jira.boardStatuses(key);
      if (_jira != jira) return;
      if (statuses == null) {
        _boardsLoaded.remove(key);
      } else {
        _boardStatuses[key] = statuses;
      }
    }));
    if (_jira != jira) return;
    notifyListeners();
    await _storage.saveBoardStatuses(_boardStatuses);
  }

  /// The boards' statuses in board order, then any other status a loaded
  /// ticket has, so no ticket is ever hidden without a way to show it.
  List<BoardStatus> get statuses {
    final projects = _tickets.map((t) => t.projectKey).toSet();
    final boards = [
      for (final p in projects)
        if (_boardStatuses[p] case final list?) list,
    ];
    final byName = <String, BoardStatus>{};
    for (final s in boards.expand((b) => b)) {
      byName.putIfAbsent(s.name, () => s);
    }
    for (final t in _tickets) {
      byName.putIfAbsent(
          t.status, () => BoardStatus(t.status, t.statusCategory));
    }
    final all = byName.values.toList();
    if (boards.length <= 1) return all;
    // Several boards have no common column order; fall back to the stages.
    const stages = ['new', 'indeterminate', '', 'done'];
    return [
      for (final stage in stages) ...all.where((s) => s.category == stage),
    ];
  }

  Ticket? ticketByKey(String key) =>
      [..._tickets, ..._involvingMe].where((t) => t.key == key).firstOrNull;

  /// The moves Jira allows for this ticket, in board order.
  Future<List<StatusTransition>?> transitionsFor(Ticket t) async {
    final list = await _jira?.transitions(t.key);
    if (list == null) return null;
    final order = [for (final s in statuses) s.name];
    int rank(StatusTransition x) {
      final i = order.indexOf(x.to.name);
      return i < 0 ? order.length : i;
    }

    return list.where((x) => x.to.name != t.status).toList()
      ..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  /// Changes the status in Jira. Returns null when it worked, else the reason.
  Future<String?> changeStatus(Ticket t, StatusTransition transition) async {
    final jira = _jira;
    if (jira == null) return 'not connected to Jira.';
    final error = await jira.applyTransition(t.key, transition.id);
    if (error != null || _jira != jira) return error;
    List<Ticket> moved(List<Ticket> list) => [
          for (final x in list)
            x.key == t.key ? x.withStatus(transition.to) : x,
        ];
    _tickets = moved(_tickets);
    _involvingMe = moved(_involvingMe);
    notifyListeners();
    await _storage.saveCache(_tickets);
    // ignore: unawaited_futures
    sync();
    return null;
  }

  List<String> get githubLogins => _githubTokens.keys.toList();

  /// Logins whose last refresh failed, with the reason.
  Map<String, GithubError> get githubErrors => {
        for (final e in _pullRequests.entries)
          if (!e.value.ok) e.key: e.value.error,
      };

  bool get pullRequestsTruncated =>
      _pullRequests.values.any((r) => r.truncated);

  /// Checks the token by using it. Nothing is saved unless it works.
  Future<GithubError> addGithubAccount(String token) async {
    final result = await _github.fetch(token);
    if (!result.ok) return result.error;
    _githubTokens[result.login] = token;
    _pullRequests[result.login] = result;
    await _storage.saveGithubAccounts(_githubTokens);
    notifyListeners();
    return GithubError.none;
  }

  Future<void> removeGithubAccount(String login) async {
    _githubTokens.remove(login);
    _pullRequests.remove(login);
    await _storage.saveGithubAccounts(_githubTokens);
    notifyListeners();
  }

  Future<void> syncPullRequests() async {
    if (_githubTokens.isEmpty || isSyncingPullRequests) return;
    isSyncingPullRequests = true;
    notifyListeners();
    await Future.wait([
      for (final MapEntry(key: login, value: token)
          in {..._githubTokens}.entries)
        _github.fetch(token).then((result) {
          if (_githubTokens[login] != token) return;
          // On failure keep showing what was loaded last.
          _pullRequests[login] = result.ok
              ? result
              : PullRequestResult(
                  login: login,
                  pullRequests: _pullRequests[login]?.pullRequests ?? [],
                  error: result.error,
                );
        }),
    ]);
    isSyncingPullRequests = false;
    notifyListeners();
    for (final login in _githubTokens.keys) {
      if (_pullRequests[login]?.ok ?? false) {
        _tellTurns('github:$login', _pullRequestTurns(login));
      }
    }
  }

  /// Every account's pull requests, most recently updated first.
  List<PullRequest> get pullRequests {
    final byId = <String, PullRequest>{};
    for (final result in _pullRequests.values) {
      for (final pr in result.pullRequests) {
        final other = byId[pr.id];
        if (other == null || pr.role.index < other.role.index) byId[pr.id] = pr;
      }
    }
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    return byId.values.toList()
      ..sort((a, b) => (b.updatedAt ?? epoch).compareTo(a.updatedAt ?? epoch));
  }

  Set<PrFlag> flagsFor(PullRequest pr) => pr.flags(seenAt: seenAt(pr.id));

  int get pullRequestsNeedingMe =>
      pullRequests.where((pr) => flagsFor(pr).isNotEmpty).length;

  List<PullRequest> pullRequestsFor(String ticketKey) =>
      pullRequests.where((pr) => pr.ticketKeys.contains(ticketKey)).toList();

  DateTime? seenAt(String id) => _seenActivity[id];

  Future<void> markSeen(String id) async {
    _seenActivity[id] = DateTime.now();
    notifyListeners();
    await _storage.saveSeenActivity(_seenActivity);
  }

  Future<void> openPullRequest(PullRequest pr) async {
    await launchUrl(Uri.parse(pr.url), mode: LaunchMode.externalApplication);
    await markSeen(pr.id);
  }

  /// New comments on [t] that are mine to answer. On teammates' tickets only
  /// the conversations I joined are.
  List<TicketComment> newCommentsOn(Ticket t) {
    final mine = scope != ViewScope.team ||
        _involvingMe.any((x) => x.key == t.key) ||
        t.comments.any((c) => c.isMine);
    return mine ? t.newComments(seenAt(t.key)) : const [];
  }

  NeedsYou get needsYou {
    bool shown(Ticket t) => !settings.hiddenProjectKeys.contains(t.projectKey);
    final estimates =
        _tickets.where((t) => t.isEstimateRequest && shown(t)).toList();
    final taken = {for (final t in estimates) t.key};
    final others =
        _involvingMe.where((t) => shown(t) && !taken.contains(t.key)).toList();
    final comments = others.where((t) => newCommentsOn(t).isNotEmpty).toList()
      ..sort((a, b) => newCommentsOn(b)
          .last
          .createdAt
          .compareTo(newCommentsOn(a).last.createdAt));
    taken.addAll(comments.map((t) => t.key));
    return NeedsYou(
      comments: comments,
      pullRequests:
          pullRequests.where((pr) => flagsFor(pr).isNotEmpty).toList(),
      estimates: estimates,
      aging: _longestFirst(others.where(
          (t) => t.assignedToMe && !taken.contains(t.key) && _isAging(t))),
    );
  }

  static final _l10n = lookupAppLocalizations(const Locale('en'));

  List<TurnEvent> _ticketTurns() {
    final now = needsYou;
    return [
      for (final t in now.comments)
        if (newCommentsOn(t).last case final c)
          TurnEvent(
            id: 'comment:${t.key}:${c.createdAt.toIso8601String()}',
            title: _l10n.notifyComment(c.author, t.key),
            body: c.text,
          ),
      for (final t in now.aging)
        TurnEvent(
          id: 'aging:${t.key}:${t.status}',
          title: _l10n.notifyAging(t.key, t.ageLabel, t.status),
          body: t.summary,
        ),
    ];
  }

  List<TurnEvent> _pullRequestTurns(String login) => [
        for (final pr in needsYou.pullRequests.where((pr) => pr.me == login))
          for (final flag in flagsFor(pr)) _pullRequestTurn(pr, flag),
      ];

  TurnEvent _pullRequestTurn(PullRequest pr, PrFlag flag) {
    final said = pr.latestWaitingComment(seenAt(pr.id));
    final isComment = flag == PrFlag.openThreads || flag == PrFlag.newComments;
    if (isComment && said != null) {
      return TurnEvent(
        id: 'comment:${pr.id}:${said.createdAt.toIso8601String()}',
        title: _l10n.notifyComment(said.author, pr.id),
        body: said.text,
      );
    }
    final what = switch (flag) {
      PrFlag.reviewRequested => _l10n.prFlagReviewRequested,
      PrFlag.changesRequested => _l10n.prFlagChangesRequested,
      PrFlag.checksFailing => _l10n.prFlagChecksFailing,
      PrFlag.conflicts => _l10n.prFlagConflicts,
      PrFlag.updatedSinceReview => _l10n.prFlagUpdated,
      PrFlag.readyToMerge => _l10n.prFlagReady,
      PrFlag.openThreads || PrFlag.newComments => _l10n.prFlagNewComments(1),
    };
    // A review is asked for once; the rest can happen again with new commits.
    final commit = flag == PrFlag.reviewRequested
        ? ''
        : pr.lastCommitAt?.toIso8601String() ?? '';
    return TurnEvent(
      id: '${flag.name}:${pr.id}:$commit',
      title: _l10n.notifyPullRequest(what, pr.id),
      body: pr.title,
    );
  }

  /// Notifies about what is new in [events], all read from [source].
  void _tellTurns(String source, List<TurnEvent> events) {
    final fresh = {
      for (final e in _turnLog.take(source, events, DateTime.now())) e.id: e,
    }.values.toList();
    // ignore: unawaited_futures
    _storage.saveTurnLog(_turnLog.entries);
    if (!settings.notifications) return;
    // Asks for permission now, not in the middle of the first real message.
    // ignore: unawaited_futures
    _notifications.prepare();
    if (fresh.length > 3) {
      // ignore: unawaited_futures
      _notifications.show(_l10n.notifyMany(fresh.length),
          fresh.map((e) => e.title).take(3).join('\n'));
      return;
    }
    for (final e in fresh) {
      // ignore: unawaited_futures
      _notifications.show(e.title, e.body);
    }
  }

  void setNotifications(bool on) {
    settings.notifications = on;
    notifyListeners();
    // ignore: unawaited_futures
    saveSettings();
    // ignore: unawaited_futures
    if (on) _notifications.prepare();
  }

  void setView(MainView v) {
    view = v;
    notifyListeners();
  }

  void setSearch(String text) {
    if (text == search) return;
    search = text;
    notifyListeners();
  }

  bool _found(Iterable<String?> texts) {
    final all = texts.nonNulls.join(' ').toLowerCase();
    return search.toLowerCase().trim().split(RegExp(r'\s+')).every(all.contains);
  }

  bool isTicketFound(Ticket t) =>
      _found([t.key, t.summary, t.projectName, t.assigneeName]);

  bool isPullRequestFound(PullRequest pr) =>
      _found([pr.id, pr.title, pr.author, pr.branch, ...pr.ticketKeys]);

  void toggleGroup(String id) {
    if (!settings.collapsedGroups.remove(id)) settings.collapsedGroups.add(id);
    _storage.saveSettings(settings);
    notifyListeners();
  }

  void setDensity(RowDensity density) {
    settings.density = density;
    _storage.saveSettings(settings);
    notifyListeners();
  }

  /// GitHub repos seen in pull requests, as suggestions for Claude Code.
  List<String> get knownRepos =>
      pullRequests.map((pr) => pr.repo).toSet().toList()..sort();

  Future<void> rememberClaudeTarget(String key, String target) async {
    settings.claudeTargets[key] = target;
    await _storage.saveSettings(settings);
  }

  void _onSyncSuccess(List<Ticket> fresh) {
    _retryTimer?.cancel();
    _retryAttempt = 0;

    final estimates = _tickets.where((t) => t.isEstimateRequest).toList();
    final byKey = {for (final t in fresh) t.key: t};

    if (fresh.any((t) => !_seenKeys.contains(t.key))) {
      newBannerDismissed = false;
    }

    final merged = [...fresh];
    for (final e in estimates) {
      if (!byKey.containsKey(e.key)) merged.add(e);
    }

    _applyManualOrder(merged);
    _tickets = merged;
    _seenKeys = fresh.map((t) => t.key).toSet()
      ..addAll(estimates.map((e) => e.key));

    conn = ConnState.ok;
    statusMessage = null;
    lastSyncedAt = DateTime.now();

    // ignore: unawaited_futures
    _loadBoardStatuses();
    // ignore: unawaited_futures
    _storage.saveCache(_tickets);
    // ignore: unawaited_futures
    _storage.saveSeenKeys(_seenKeys);
  }

  void _onSyncFailure(SyncResult result) {
    statusMessage = result.message;
    if (result.error == SyncErrorKind.auth) {
      conn = ConnState.authError;
      _retryTimer?.cancel();
    } else {
      conn = ConnState.offline;
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    const schedule = [30, 60, 120, 300];
    final secs = schedule[_retryAttempt.clamp(0, schedule.length - 1)];
    _retryAttempt++;
    _retryTimer = Timer(Duration(seconds: secs), sync);
  }

  void _applyManualOrder(List<Ticket> tickets) {
    for (final t in tickets) {
      t.manualOrder = _manualOrder[t.key] ?? 1 << 20;
    }
  }

  Future<void> reorderWithin(String status, List<Ticket> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      ordered[i].manualOrder = i;
      _manualOrder[ordered[i].key] = i;
    }
    await _storage.saveManualOrder(_manualOrder);
    notifyListeners();
  }

  List<Ticket> get _visibleTickets {
    return _tickets.where((t) {
      if (settings.hiddenProjectKeys.contains(t.projectKey)) return false;
      return t.isEstimateRequest || _isOfShownTeammate(t);
    }).toList();
  }

  /// False on the team view for tickets of people who are switched off there.
  bool _isOfShownTeammate(Ticket t) {
    if (scope != ViewScope.team) return true;
    for (final m in settings.team) {
      if (m.isAssignee(accountId: t.assigneeId, email: t.assigneeEmail)) {
        return m.visible;
      }
    }
    // A member saved by email can't be matched when Jira hides the address.
    return t.assigneeEmail == null;
  }

  Map<String, List<Ticket>> get groupedByStatus {
    final map = <String, List<Ticket>>{};
    for (final t in _visibleTickets) {
      final bucket = t.isEstimateRequest ? 'Needs Attention' : t.status;
      if (!t.isEstimateRequest &&
          !settings.isStatusVisible(t.status, t.statusCategory)) {
        continue;
      }
      map.putIfAbsent(bucket, () => []).add(t);
    }
    for (final list in map.values) {
      list.sort((a, b) {
        final p = a.priorityRank.compareTo(b.priorityRank);
        if (p != 0) return p;
        return a.manualOrder.compareTo(b.manualOrder);
      });
    }
    return map;
  }

  bool _isAging(Ticket t) {
    final rule = settings.agingRuleFor(BoardStatus(t.status, t.statusCategory));
    final days = settings.agingUsesBusinessDays
        ? t.businessDaysInStatus
        : t.calendarDaysInStatus;
    return rule.alertEnabled && days >= rule.thresholdDays;
  }

  List<Ticket> _longestFirst(Iterable<Ticket> tickets) => tickets.toList()
    ..sort((a, b) {
      final byTime = (b.timeInStatus ?? Duration.zero)
          .compareTo(a.timeInStatus ?? Duration.zero);
      if (byTime != 0) return byTime;
      return a.priorityRank.compareTo(b.priorityRank);
    });

  List<Ticket> get agingTickets =>
      _longestFirst(_visibleTickets.where(_isAging));

  Map<String, int> get statusCounts {
    final map = <String, int>{};
    for (final t in _visibleTickets) {
      if (t.isEstimateRequest) continue;
      map[t.status] = (map[t.status] ?? 0) + 1;
    }
    return map;
  }

  Map<String, ({String name, int count})> get projectsWithCounts {
    final map = <String, ({String name, int count})>{};
    for (final t in _tickets) {
      if (t.projectKey.isEmpty || t.isEstimateRequest) continue;
      map.putIfAbsent(t.projectKey, () => (name: t.projectName, count: 0));
    }
    for (final t in _tickets) {
      if (t.projectKey.isEmpty || t.isEstimateRequest) continue;
      if (!settings.isStatusVisible(t.status, t.statusCategory)) continue;
      if (!_isOfShownTeammate(t)) continue;
      final e = map[t.projectKey]!;
      map[t.projectKey] = (name: e.name, count: e.count + 1);
    }
    return map;
  }

  /// Whether rows need to say which project they belong to.
  bool get showsSeveralProjects =>
      _tickets
          .map((t) => t.projectKey)
          .where((k) => !settings.hiddenProjectKeys.contains(k))
          .toSet()
          .length >
      1;

  /// Tickets nobody has started that arrived since the last working day.
  List<Ticket> get newTickets => _visibleTickets
      .where((t) =>
          !t.isEstimateRequest &&
          (t.statusCategory == 'new' || t.status == 'New') &&
          t.businessDaysInStatus <= 1)
      .toList();

  void setScope(ViewScope s) {
    scope = s;
    notifyListeners();
    sync();
  }

  void dismissNewBanner() {
    newBannerDismissed = true;
    notifyListeners();
  }

  void toggleStatusVisible(BoardStatus s) {
    settings.statusVisible[s.name] =
        !settings.isStatusVisible(s.name, s.category);
    _storage.saveSettings(settings);
    notifyListeners();
  }

  /// Turns the default rule for a status into a saved one that can be edited.
  StatusAgingRule editableAgingRule(BoardStatus s) {
    final rule = settings.agingRuleFor(s);
    if (!settings.agingRules.contains(rule)) settings.agingRules.add(rule);
    return rule;
  }

  void setThemeMode(String mode) {
    settings.themeMode = mode;
    _storage.saveSettings(settings);
    notifyListeners();
  }

  void toggleProjectHidden(String projectKey) {
    if (settings.hiddenProjectKeys.contains(projectKey)) {
      settings.hiddenProjectKeys.remove(projectKey);
    } else {
      settings.hiddenProjectKeys.add(projectKey);
    }
    _storage.saveSettings(settings);
    notifyListeners();
  }

  void toggleTeamMemberVisible(TeamMember m) {
    m.visible = !m.visible;
    _storage.saveSettings(settings);
    notifyListeners();
  }

  Future<void> addTeamMember(Person person) async {
    final id = person.accountId;
    if (id == null || settings.team.any((m) => m.accountId == id)) return;
    settings.team.add(TeamMember(name: person.name, accountId: id));
    await _storage.saveSettings(settings);
    notifyListeners();
    if (scope == ViewScope.team) await sync();
  }

  Future<void> removeTeamMember(TeamMember m) async {
    settings.team.remove(m);
    await _storage.saveSettings(settings);
    notifyListeners();
    if (scope == ViewScope.team) await sync();
  }

  Future<void> saveSettings() async {
    await _storage.saveSettings(settings);
    _startPolling();
    notifyListeners();
  }

  List<Ticket> get allTickets => List.unmodifiable(_tickets);

  Future<void> openInBrowser(String key) async {
    if (_creds == null) return;
    // ignore: unawaited_futures
    markSeen(key);
    final url = Uri.parse(_creds!.browseUrl(key));
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// Everyone in Jira, by name. Read once per run. When Jira refuses, the
  /// people on the loaded tickets and in the team list.
  Future<List<Person>> loadPeople() async {
    final jira = _jira;
    final all = await (_people ??= jira?.people());
    if (all == null && _jira == jira) _people = null;
    final people = all?.toList() ?? _knownPeople();
    return people
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  List<Person> _knownPeople() {
    final byName = <String, Person>{};
    void add(String? name, [String? id]) {
      if (name == null || name.isEmpty) return;
      if (byName[name]?.accountId != null) return;
      byName[name] = Person(name: name, accountId: id);
    }

    for (final m in settings.team) {
      add(m.name, m.accountId);
    }
    for (final t in _tickets) {
      add(t.assigneeName, t.assigneeId);
      for (final c in t.comments) {
        add(c.author);
      }
    }
    return byName.values.toList();
  }

  Future<bool> addAttention(String key, String requestedBy) async {
    if (_jira == null) return false;
    final cleanKey = key.trim().toUpperCase();
    final t = await _jira!.fetchOne(cleanKey, asEstimate: true);
    if (t == null) return false;
    await attention.add(cleanKey, requestedBy);
    if (!_tickets.any((x) => x.key == t.key && x.isEstimateRequest)) {
      _tickets.add(t);
      await _storage.saveCache(_tickets);
    }
    notifyListeners();
    return true;
  }

  Future<void> markAttentionDone(String key) async {
    await attention.markDone(key);
    _tickets.removeWhere((t) => t.key == key && t.isEstimateRequest);
    await _storage.saveCache(_tickets);
    notifyListeners();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _updateTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }
}
