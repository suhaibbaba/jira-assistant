import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/config/app_info.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/sidebar.dart';
import 'package:triage/widgets/ticket_tile.dart';
import 'package:triage/widgets/ui/ui.dart';
import 'package:triage/screens/pull_requests_view.dart';
import 'package:triage/screens/settings_screen.dart';
import 'package:triage/screens/digest_screen.dart';
import 'package:triage/screens/time_screen.dart';

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final view = context.select<AppState, MainView>((app) => app.view);
    return Scaffold(
      backgroundColor: AppColors.bgContent,
      body: Column(
        children: [
          const _Toolbar(),
          const _UpdateBar(),
          const _ConnectionBar(),
          Expanded(
            child: view == MainView.pullRequests
                ? const PullRequestsView()
                : const Row(
                    children: [
                      Sidebar(),
                      Expanded(child: _Board()),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    return Container(
      height: 56,
      color: AppColors.header,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Image.asset(AppInfo.logoAsset, width: 32, height: 32),
          const SizedBox(width: 10),
          Text(AppInfo.appNameFull,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onHeader)),
          const SizedBox(width: 18),
          AppSegmentedControl(
            onHeader: true,
            options: [
              l10n.mainTickets,
              app.pullRequestsNeedingMe == 0
                  ? l10n.mainPullRequests
                  : l10n.mainPullRequestsCount(app.pullRequestsNeedingMe),
            ],
            selectedIndex: app.view.index,
            onSelect: (i) => app.setView(MainView.values[i]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _SyncButton(app: app),
            ),
          ),
          HeaderIconButton(
              icon: Icons.add,
              tooltip: l10n.boardTooltipAddAttention,
              onTap: () => _showAddDialog(context)),
          HeaderIconButton(
              icon: Icons.wb_sunny_outlined,
              tooltip: l10n.boardTooltipMorningDigest,
              onTap: () => open(const DigestScreen())),
          HeaderIconButton(
              icon: Icons.timer_outlined,
              tooltip: l10n.boardTooltipTimeTracking,
              onTap: () => open(const TimeScreen())),
          HeaderIconButton(
              icon: AppColors.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              tooltip:
                  AppColors.isDark ? l10n.themeUseLight : l10n.themeUseDark,
              onTap: () =>
                  app.setThemeMode(AppColors.isDark ? 'light' : 'dark')),
          HeaderIconButton(
              icon: Icons.settings_outlined,
              tooltip: l10n.boardTooltipSettings,
              onTap: () => open(const SettingsScreen())),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyController = TextEditingController();
    final byController = TextEditingController();
    showAppDialog(
      context: context,
      title: l10n.boardAddDialogTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DialogHint(l10n.boardAddDialogHint),
          const SizedBox(height: 12),
          AppTextField(
            controller: keyController,
            label: l10n.boardAddTicketKeyLabel,
            hint: l10n.boardAddTicketKeyHint,
            labelAbove: true,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: byController,
            label: l10n.boardAddSentByLabel,
            hint: l10n.boardAddSentByHint,
            labelAbove: true,
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: () async {
            final key = keyController.text.trim();
            final by = byController.text.trim();
            Navigator.of(context, rootNavigator: true).pop();
            if (key.isEmpty) return;
            final ok = await context.read<AppState>().addAttention(
                key, by.isEmpty ? l10n.boardAddUnknownSender : by);
            if (context.mounted && !ok) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.boardTicketNotFound(key))));
            }
          },
          child: Text(l10n.commonAdd),
        ),
      ],
    );
  }
}

class _SyncButton extends StatelessWidget {
  final AppState app;
  const _SyncButton({required this.app});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = app.isSyncing || app.isSyncingPullRequests;
    String when() {
      final t = app.lastSyncedAt;
      if (t == null) return l10n.boardSyncedNever;
      final d = DateTime.now().difference(t);
      if (d.inMinutes < 1) return l10n.boardSyncedJustNow;
      if (d.inMinutes < 60) return l10n.boardSyncedMinutesAgo(d.inMinutes);
      return l10n.boardSyncedHoursAgo(d.inHours);
    }

    return TextButton.icon(
      onPressed: busy ? null : app.sync,
      icon: busy
          ? SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.headerMuted))
          : const Icon(Icons.sync, size: 17),
      label: Text(l10n.boardSyncedLabel(when()),
          maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.headerMuted,
        disabledForegroundColor: AppColors.headerMuted,
        textStyle:
            const TextStyle(fontFamily: AppTypography.family, fontSize: 12),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.br8),
      ),
    );
  }
}

class _UpdateBar extends StatelessWidget {
  const _UpdateBar();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final update = app.availableUpdate;
    if (update == null) return const SizedBox.shrink();
    // Windows auto-installs once downloaded; macOS (or a failed Windows
    // download) falls back to downloading the installer in the browser.
    final String label;
    if (app.isInstallingUpdate) {
      label = l10n.updateInstalling(update.version);
    } else if (app.isDownloadingUpdate) {
      label = l10n.updateDownloading(update.version);
    } else if (app.isUpdateReady) {
      label = l10n.updateReady(update.version);
    } else {
      label = l10n.updateBanner(update.version);
    }
    final canClick = !app.isInstallingUpdate && !app.isDownloadingUpdate;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        border:
            Border(bottom: BorderSide(color: AppColors.separator, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: MouseRegion(
              cursor: canClick ? SystemMouseCursors.click : MouseCursor.defer,
              child: GestureDetector(
                onTap: canClick ? () => app.installUpdate() : null,
                child: Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent)),
              ),
            ),
          ),
          Tooltip(
            message: l10n.updateDismissTooltip,
            child: InkWell(
              onTap: () => app.dismissUpdate(),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.close, size: 14, color: AppColors.text2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionBar extends StatelessWidget {
  const _ConnectionBar();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    if (app.conn == ConnState.ok || app.conn == ConnState.unconfigured) {
      return const SizedBox.shrink();
    }
    final isAuth = app.conn == ConnState.authError;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      color: isAuth ? AppColors.errorSurface : AppColors.warningSurface,
      child: Row(
        children: [
          Text(isAuth ? '🔒 ' : '⚠️ '),
          Expanded(
            child: Text(
              isAuth
                  ? l10n.boardConnAuthExpired
                  : (app.statusMessage ?? l10n.boardConnOffline),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isAuth ? AppColors.errorText : AppColors.warningText),
            ),
          ),
          if (isAuth)
            TextButton(
              onPressed: () => app.signOut(),
              child: Text(l10n.boardConnReconnect,
                  style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final grouped = app.groupedByStatus;

    final sections = [
      for (final s in app.statuses)
        if (grouped.containsKey(s.name)) s,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      children: [
        if (grouped['Needs Attention'] != null)
          _StatusSection(
            status: const BoardStatus('Needs Attention', ''),
            tickets: grouped['Needs Attention']!,
            draggable: false,
          ),
        for (final s in sections)
          _StatusSection(status: s, tickets: grouped[s.name]!),
        if (sections.isEmpty && grouped['Needs Attention'] == null)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Center(
              child: Text(l10n.boardNoTicketsMatch,
                  style: TextStyle(color: AppColors.text3, fontSize: 14)),
            ),
          ),
      ],
    );
  }
}

class _StatusSection extends StatelessWidget {
  final BoardStatus status;
  final List<Ticket> tickets;
  final bool draggable;

  const _StatusSection({
    required this.status,
    required this.tickets,
    this.draggable = true,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: status.name == 'Needs Attention'
                ? l10n.statusNeedsAttention
                : status.name,
            count: tickets.length,
            color: AppColors.statusColor(status.name, status.category),
          ),
          const SizedBox(height: 10),
          if (draggable)
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (oldIndex, newIndex) {
                final list = [...tickets];
                list.insert(newIndex, list.removeAt(oldIndex));
                app.reorderWithin(status.name, list);
              },
              children: [
                for (final (i, t) in tickets.indexed)
                  TicketTile(key: ValueKey(t.key), ticket: t, dragIndex: i),
              ],
            )
          else
            for (final t in tickets)
              TicketTile(ticket: t, alignWithDraggable: true),
        ],
      ),
    );
  }
}
