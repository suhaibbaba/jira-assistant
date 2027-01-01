// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEmDash => '—';

  @override
  String boardToolbarDomain(String domain) {
    return '· $domain';
  }

  @override
  String get boardTooltipTimeTracking => 'Time tracking';

  @override
  String get boardTooltipMorningDigest => 'Morning digest';

  @override
  String get boardTooltipAddAttention => 'Add ticket that needs attention';

  @override
  String get boardTooltipSettings => 'Settings';

  @override
  String get boardNewTicket => 'New ticket';

  @override
  String get boardAddDialogTitle => 'Needs attention';

  @override
  String get boardAddDialogHint =>
      'Add a ticket someone sent you (e.g. for an estimate). The time is recorded automatically.';

  @override
  String get boardAddTicketKeyLabel => 'Ticket key';

  @override
  String get boardAddTicketKeyHint => 'PAY-123';

  @override
  String get boardAddSentByLabel => 'Sent by';

  @override
  String get boardAddSentByHint => 'Type a name, or @ to pick from Jira';

  @override
  String get boardAddTicketKeyRequired => 'Enter the ticket key.';

  @override
  String get boardAddSentByRequired => 'Enter who sent it.';

  @override
  String boardTicketNotFound(String key) {
    return 'Could not find ticket \"$key\".';
  }

  @override
  String get boardSyncedNever => 'never';

  @override
  String get boardSyncedJustNow => 'just now';

  @override
  String boardSyncedMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String boardSyncedHoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String boardSyncedLabel(String when) {
    return 'Synced $when';
  }

  @override
  String get boardConnAuthExpired =>
      'Your Jira token expired — reconnect to continue.';

  @override
  String get boardConnOffline => 'Offline — showing last synced data.';

  @override
  String get boardConnReconnect => 'Reconnect';

  @override
  String boardNewTicketsBanner(int count) {
    return '$count new tickets need attention';
  }

  @override
  String get boardNoTicketsMatch => 'No tickets match your current filters.';

  @override
  String get statusNeedsAttention => 'Needs Attention';

  @override
  String get connectSubtitle => 'Sign in with your Jira account';

  @override
  String connectErrorBanner(String error) {
    return '⚠️ $error';
  }

  @override
  String get connectErrDomainEmpty => 'Enter your Jira domain.';

  @override
  String get connectErrDomainInvalid =>
      'Domain looks invalid — e.g. yourcompany.atlassian.net';

  @override
  String get connectErrEmailEmpty => 'Enter your email.';

  @override
  String get connectErrEmailInvalid => 'Email format looks invalid.';

  @override
  String get connectErrTokenEmpty => 'Paste your API token.';

  @override
  String get connectErrTokenShort =>
      'That token looks too short — paste the full API token.';

  @override
  String get connectErrAuth =>
      'Could not authenticate. Check email and API token.';

  @override
  String get connectErrNetwork => 'Could not reach Jira.';

  @override
  String get connectDomainLabel => 'Jira Domain';

  @override
  String get connectDomainHint => 'yourcompany.atlassian.net';

  @override
  String get connectEmailLabel => 'Email';

  @override
  String get connectEmailHint => 'you@company.com';

  @override
  String get connectTokenLabel => 'API Token';

  @override
  String get connectTokenHint => 'Paste your API token';

  @override
  String get connectJqlLabel => 'JQL filter (optional)';

  @override
  String get connectJqlHint => 'project = \"ABC\" AND sprint in openSprints()';

  @override
  String get connectLoadTickets => 'Load Tickets  →';

  @override
  String get connectGetToken => '🔒 Get an API token ↗';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSavedToast => 'Settings saved ✓';

  @override
  String get settingsSectionAging => 'Aging alerts per status';

  @override
  String get settingsSectionTeam => 'Team members';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsAgingNewHint => 'Nobody has started these yet';

  @override
  String settingsDaysShort(int days) {
    return '${days}d';
  }

  @override
  String get settingsMorningDigestTime => 'Morning digest time';

  @override
  String get settingsSyncInterval => 'Sync interval';

  @override
  String get settingsSync5m => '5m';

  @override
  String get settingsSync15m => '15m';

  @override
  String get settingsSync30m => '30m';

  @override
  String get settingsAgingCounts => 'Aging counts';

  @override
  String get settingsBusinessDays => 'Business days';

  @override
  String get settingsCalendarDays => 'Calendar';

  @override
  String get settingsTeamHint => 'Type @ to add someone from Jira';

  @override
  String get settingsDisconnect => 'Disconnect & erase all data';

  @override
  String get timeTitle => 'Time tracking';

  @override
  String get timeExport => 'Export';

  @override
  String get timeSectionLog => 'Log time';

  @override
  String get timeTicketLabel => 'Ticket';

  @override
  String get timeNoTicketOption => '📝 No ticket — add note';

  @override
  String get timeHoursLabel => 'Hours';

  @override
  String get timeNoteLabel => 'What did you work on?';

  @override
  String get timeNoteHint => 'e.g. Sprint planning, interview, helping QA…';

  @override
  String get timeWorkTypeLabel => 'Work type';

  @override
  String get timeAddEntry => 'Add entry';

  @override
  String timeTodayLabel(String date) {
    return 'Today — $date';
  }

  @override
  String timeTotalHours(String hours) {
    return '${hours}h total';
  }

  @override
  String get timeNothingLogged => 'Nothing logged yet today.';

  @override
  String get timeErrInvalidHours => 'Enter valid hours.';

  @override
  String get timeErrNoteRequired => 'Write a short note about the work.';

  @override
  String get timeErrPickTicket => 'Pick a ticket, or choose the note option.';

  @override
  String get timeSummaryTitle => 'End of Day Summary';

  @override
  String get timeCopied => 'Copied to clipboard ✓';

  @override
  String timeNotePrefix(String label) {
    return '📝 $label';
  }

  @override
  String timeHoursShort(String hours) {
    return '${hours}h';
  }

  @override
  String get workTypeMeeting => 'Meeting';

  @override
  String get workTypeDevelopment => 'Development';

  @override
  String get workTypeCodeReview => 'Code Review';

  @override
  String get workTypeBugFix => 'Bug Fix';

  @override
  String get workTypeDocumentation => 'Documentation';

  @override
  String get workTypeOther => 'Other';

  @override
  String get digestTitle => 'Good morning';

  @override
  String digestDateSeparator(String date) {
    return '· $date';
  }

  @override
  String digestAgingBanner(int count) {
    return '$count tickets are aging';
  }

  @override
  String get digestAgingSubtitle => 'Past your threshold · oldest first';

  @override
  String get digestSectionAging => 'Aging — needs attention';

  @override
  String get digestSectionNew => 'New since yesterday';

  @override
  String get digestFooter => 'Change which statuses age in Settings.';

  @override
  String get sidebarScopeLabel => 'Show tickets';

  @override
  String get sidebarMyTickets => 'Mine';

  @override
  String get sidebarTeam => 'Team';

  @override
  String get sidebarTeammates => 'Teammates';

  @override
  String get sidebarProjects => 'Projects';

  @override
  String cardAgePill(String age, String status) {
    return '$age in $status';
  }

  @override
  String cardAttentionFrom(String sender, String ago) {
    return 'From $sender, $ago';
  }

  @override
  String get cardMarkDone => 'Done';

  @override
  String get detailUnassigned => 'Unassigned';

  @override
  String get detailDescription => 'Description';

  @override
  String get detailAssignee => 'Assignee';

  @override
  String get detailProject => 'Project';

  @override
  String get detailInStatus => 'In status';

  @override
  String get detailType => 'Type';

  @override
  String detailProjectValue(String project) {
    return '$project';
  }

  @override
  String detailTypeValue(String type) {
    return '$type';
  }

  @override
  String get detailOpenInJira => 'Open in Jira  ↗';

  @override
  String updateBanner(String version) {
    return 'v$version available — Download ↗';
  }

  @override
  String updateDownloading(String version) {
    return 'Downloading v$version…';
  }

  @override
  String updateReady(String version) {
    return 'v$version is ready — Restart to update';
  }

  @override
  String updateInstalling(String version) {
    return 'Installing v$version…';
  }

  @override
  String get updateDismissTooltip => 'Dismiss this version';

  @override
  String get mainNeedsYou => 'Needs you';

  @override
  String get needsYouComments => 'New comments';

  @override
  String get needsYouPullRequests => 'Pull requests';

  @override
  String get needsYouEstimates => 'Sent to you';

  @override
  String get needsYouAging => 'Waiting too long';

  @override
  String get needsYouEmpty => 'Nothing needs you right now.';

  @override
  String notifyComment(String author, String subject) {
    return '$author commented on $subject';
  }

  @override
  String notifyAging(String ticket, String age, String status) {
    return '$ticket has been $age in $status';
  }

  @override
  String notifyPullRequest(String what, String pullRequest) {
    return '$what: $pullRequest';
  }

  @override
  String notifyMany(int count) {
    return '$count new things need you';
  }

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsHint =>
      'Only when it is your turn, and while the app is open';

  @override
  String get mainTickets => 'Tickets';

  @override
  String get mainPullRequests => 'Pull requests';

  @override
  String get sidebarCreated => 'Created';

  @override
  String get prSectionReview => 'Waiting for your review';

  @override
  String get prSectionMineAction => 'Yours — needs you';

  @override
  String get prSectionReviewedAction => 'Reviewed by you — something new';

  @override
  String get prSectionMineWaiting => 'Yours — waiting on others';

  @override
  String get prSectionReviewedQuiet => 'Reviewed by you — nothing new';

  @override
  String get prFlagReviewRequested => 'Review requested';

  @override
  String get prFlagChangesRequested => 'Changes requested';

  @override
  String prFlagOpenThreads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open threads',
      one: '1 open thread',
    );
    return '$_temp0';
  }

  @override
  String prFlagNewComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new comments',
      one: '1 new comment',
    );
    return '$_temp0';
  }

  @override
  String get prFlagChecksFailing => 'Checks failing';

  @override
  String get prFlagConflicts => 'Merge conflicts';

  @override
  String get prFlagUpdated => 'New commits since your review';

  @override
  String get prFlagReady => 'Approved — ready to merge';

  @override
  String get prStateDraft => 'Draft';

  @override
  String get prStateChecksRunning => 'Checks running';

  @override
  String get prStateWaiting => 'Waiting for review';

  @override
  String get prStateApproved => 'Approved';

  @override
  String prMeta(String author, String branch, String base) {
    return '$author · $branch → $base';
  }

  @override
  String prSize(int additions, int deletions, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '+$additions −$deletions · $_temp0';
  }

  @override
  String get prEmpty =>
      'No open pull requests are waiting for you, and you have none open.';

  @override
  String get prConnectTitle => 'See your pull requests here';

  @override
  String get prConnectBody =>
      'Connect GitHub to see the pull requests you opened, the ones waiting for your review, and new comments.';

  @override
  String get prConnectButton => 'Connect GitHub';

  @override
  String get prTruncated =>
      'Only the 50 most recently updated pull requests of each kind are shown.';

  @override
  String prErrorAuth(String login) {
    return 'GitHub no longer accepts the token for $login. Remove the account in Settings and add it again.';
  }

  @override
  String prErrorOther(String login) {
    return 'Could not refresh the pull requests of $login. Showing the last ones loaded.';
  }

  @override
  String commentPreview(String author, String ago, String text) {
    return '$author, $ago: $text';
  }

  @override
  String cardNewComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new comments',
      one: '1 new comment',
    );
    return '$_temp0';
  }

  @override
  String get detailComments => 'Latest comments';

  @override
  String get detailPullRequests => 'Pull requests';

  @override
  String get claudeAsk => 'Ask Claude';

  @override
  String claudeDialogTitle(String subject) {
    return 'Ask Claude about $subject';
  }

  @override
  String get claudeTaskTest => 'Test it';

  @override
  String get claudeTaskReview => 'Review it';

  @override
  String get claudeTaskFixComments => 'Fix comments';

  @override
  String get claudeTaskImplement => 'Work on it';

  @override
  String get claudeTaskExplain => 'Explain & estimate';

  @override
  String get claudeTargetLabel => 'Project';

  @override
  String get claudeTargetHint => 'owner/name on GitHub, or a full folder path';

  @override
  String get claudePromptLabel => 'What Claude will be asked';

  @override
  String get claudeDialogHint =>
      'Opens Claude Code in a terminal inside the project, with this text typed in. Nothing runs until you press Enter there.';

  @override
  String get claudeOpen => 'Open Claude';

  @override
  String get claudeErrTarget =>
      'Enter the project as owner/name, or a full folder path.';

  @override
  String get claudeErrNotInstalled =>
      'Could not open Claude Code. Start “claude” in a terminal once, send any message, then try again.';

  @override
  String get settingsSectionGithub => 'GitHub — pull requests';

  @override
  String get settingsGithubTokenHint =>
      'Paste a GitHub token (one per account)';

  @override
  String get settingsGithubConnect => 'Connect';

  @override
  String get settingsGithubGetToken => 'Create a token ↗';

  @override
  String get settingsGithubHelp =>
      'A classic token needs the “repo” scope. The app only reads from GitHub.';

  @override
  String get settingsGithubErrAuth => 'GitHub did not accept this token.';

  @override
  String get settingsGithubErrOther => 'Could not reach GitHub. Try again.';

  @override
  String get themeUseDark => 'Use dark mode';

  @override
  String get themeUseLight => 'Use light mode';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get statusChangeTooltip => 'Change status in Jira';

  @override
  String get statusLoadFailed =>
      'Could not load the statuses from Jira. Check your connection and try again.';

  @override
  String statusNoMoves(String ticket) {
    return 'Jira allows no status change for $ticket right now.';
  }

  @override
  String statusNeedsJira(String status) {
    return 'Moving to $status needs more details. Opening the ticket in Jira.';
  }

  @override
  String statusChanged(String ticket, String status) {
    return '$ticket moved to $status';
  }

  @override
  String statusChangeFailed(String ticket, String reason) {
    return 'Could not move $ticket: $reason';
  }

  @override
  String get sidebarSearch => 'Search';

  @override
  String get sidebarSearchClear => 'Clear search';

  @override
  String get sidebarStatuses => 'Statuses';

  @override
  String get sidebarOpen => 'Show sidebar';

  @override
  String get boardSyncNow => 'Sync now';

  @override
  String boardShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get searchNothing => 'Nothing matches your search.';

  @override
  String get settingsDensity => 'List rows';

  @override
  String get settingsDensityCompact => 'Compact';

  @override
  String get settingsDensityComfortable => 'Comfortable';

  @override
  String prSelect(String pr) {
    return 'Select $pr';
  }

  @override
  String get prSelectAll => 'Select all';

  @override
  String get prSelectNone => 'Select none';

  @override
  String get prClearSelection => 'Clear selection';

  @override
  String prSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pull requests selected',
      one: '1 pull request selected',
    );
    return '$_temp0';
  }

  @override
  String claudeBulkTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ask Claude about $count pull requests',
      one: 'Ask Claude about 1 pull request',
    );
    return '$_temp0';
  }

  @override
  String claudeBulkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Opens $count terminals with Claude Code, one for each project, with this text and that project’s pull requests typed in. Nothing runs until you press Enter in each.',
      one:
          'Opens Claude Code in a terminal inside the project, with this text and the pull requests typed in. Nothing runs until you press Enter there.',
    );
    return '$_temp0';
  }

  @override
  String get claudeBulkPromptLabel => 'What you need from Claude';

  @override
  String claudeBulkProject(String repo, String prs) {
    return '$repo: $prs';
  }

  @override
  String claudeErrTooLong(String repo) {
    return 'That is too much text for $repo. Select fewer pull requests, or shorten what you ask.';
  }
}
