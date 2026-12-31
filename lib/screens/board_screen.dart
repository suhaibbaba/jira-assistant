import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/config/app_info.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/person_field.dart';
import 'package:triage/widgets/sidebar.dart';
import 'package:triage/widgets/ticket_tile.dart';
import 'package:triage/widgets/ui/ui.dart';
import 'package:triage/screens/needs_you_view.dart';
import 'package:triage/screens/pull_requests_view.dart';
import 'package:triage/screens/settings_screen.dart';
import 'package:triage/screens/digest_screen.dart';
import 'package:triage/screens/time_screen.dart';

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final view = context.select<AppState, MainView>((app) => app.view);
    return Scaffold(
      backgroundColor: t.pageBase,
      body: GlassBackground(
        child: Center(
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: t.maxContentWidth + t.pagePadding * 2),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      t.pagePadding, t.pagePadding, t.pagePadding, 0),
                  child: const Column(
                    children: [_TopBar(), _UpdateBar(), _ConnectionBar()],
                  ),
                ),
                // The lists reach the window edges and pad themselves, so
                // that the card shadows are not cut off.
                Expanded(
                  child: switch (view) {
                    MainView.needsYou => const NeedsYouView(),
                    MainView.tickets => const _TicketsView(),
                    MainView.pullRequests => const PullRequestsView(),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final needsYou = app.needsYou.count;
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    return SizedBox(
      width: double.infinity,
      child: GlassSurface(
        borderRadius: t.barRadius,
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        // Two groups pushed apart; the second one moves to its own line when
        // the window is narrow.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          runSpacing: 10,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 20,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          color: t.accent, borderRadius: t.rowRadius),
                      child: Image.asset(AppInfo.logoAsset,
                          excludeFromSemantics: true),
                    ),
                    const SizedBox(width: 9),
                    Text(AppInfo.appNameFull, style: t.appTitle),
                  ],
                ),
                AppSegmentedControl(
                  options: [
                    needsYou == 0
                        ? l10n.mainNeedsYou
                        : l10n.mainNeedsYouCount(needsYou),
                    l10n.mainTickets,
                    app.pullRequestsNeedingMe == 0
                        ? l10n.mainPullRequests
                        : l10n.mainPullRequestsCount(app.pullRequestsNeedingMe),
                  ],
                  selectedIndex: app.view.index,
                  onSelect: (i) => app.setView(MainView.values[i]),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 10,
              children: [
                _SyncButton(app: app),
                Tooltip(
                  message: l10n.boardTooltipAddAttention,
                  child: DeskButton(
                    label: l10n.boardNewTicket,
                    icon: Icons.add,
                    style: DeskButtonStyle.primary,
                    onTap: () => _showAddDialog(context),
                  ),
                ),
                DeskIconButton(
                    icon: AppColors.isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    tooltip: AppColors.isDark
                        ? l10n.themeUseLight
                        : l10n.themeUseDark,
                    onTap: () =>
                        app.setThemeMode(AppColors.isDark ? 'light' : 'dark')),
                DeskIconButton(
                    icon: Icons.today_outlined,
                    tooltip: l10n.boardTooltipMorningDigest,
                    onTap: () => open(const DigestScreen())),
                DeskIconButton(
                    icon: Icons.timer_outlined,
                    tooltip: l10n.boardTooltipTimeTracking,
                    onTap: () => open(const TimeScreen())),
                DeskIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: l10n.boardTooltipSettings,
                    onTap: () => open(const SettingsScreen())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final entry = await showDialog<({String key, String sender})>(
      context: context,
      builder: (_) => const _AddAttentionDialog(),
    );
    if (entry == null || !context.mounted) return;
    final ok =
        await context.read<AppState>().addAttention(entry.key, entry.sender);
    if (context.mounted && !ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              AppLocalizations.of(context).boardTicketNotFound(entry.key))));
    }
  }
}

/// Asks for a ticket and who sent it. Both are needed before it can be added.
class _AddAttentionDialog extends StatefulWidget {
  const _AddAttentionDialog();

  @override
  State<_AddAttentionDialog> createState() => _AddAttentionDialogState();
}

class _AddAttentionDialogState extends State<_AddAttentionDialog> {
  final _key = TextEditingController();
  final _sender = TextEditingController();

  /// Fields that were left or changed; only those may show an error.
  final _touched = <TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final field in [_key, _sender]) {
      var before = '';
      field.addListener(() {
        if (field.text == before) return;
        before = field.text;
        // A lone "@" is someone about to pick a person, not a mistake yet.
        setState(() => field.text.trim() == '@'
            ? _touched.remove(field)
            : _touched.add(field));
      });
    }
  }

  @override
  void dispose() {
    _key.dispose();
    _sender.dispose();
    super.dispose();
  }

  bool _isEmpty(TextEditingController field) =>
      PersonField.nameIn(field.text).isEmpty;

  bool get _complete => !_isEmpty(_key) && !_isEmpty(_sender);

  String? _errorFor(TextEditingController field, String error) =>
      _touched.contains(field) && _isEmpty(field) ? error : null;

  void _submit() {
    if (!_complete) {
      setState(() => _touched.addAll([_key, _sender]));
      return;
    }
    Navigator.of(context)
        .pop((key: _key.text.trim(), sender: PersonField.nameIn(_sender.text)));
  }

  /// Marks [field] as touched once the cursor leaves it.
  Widget _watch(TextEditingController field, Widget child) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) {
          if (!focused) setState(() => _touched.add(field));
        },
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.boardAddDialogTitle, style: AppTypography.dialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DialogHint(l10n.boardAddDialogHint),
          const SizedBox(height: 12),
          _watch(
            _key,
            AppTextField(
              controller: _key,
              label: l10n.boardAddTicketKeyLabel,
              hint: l10n.boardAddTicketKeyHint,
              labelAbove: true,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              errorText: _errorFor(_key, l10n.boardAddTicketKeyRequired),
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 14),
          _watch(
            _sender,
            PersonField(
              controller: _sender,
              label: l10n.boardAddSentByLabel,
              errorText: _errorFor(_sender, l10n.boardAddSentByRequired),
              onSubmitted: _submit,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: _complete ? _submit : null, child: Text(l10n.commonAdd)),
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

    final t = DeskTheme.of(context);
    final radius = BorderRadius.circular(t.controlHeight / 2);
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: busy ? null : app.sync,
        borderRadius: radius,
        builder: (context, hovered) => Container(
          constraints: BoxConstraints(minHeight: t.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: t.iconSize,
                height: t.iconSize,
                child: busy
                    ? Padding(
                        padding: const EdgeInsets.all(2),
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: t.textSecondary))
                    : Icon(Icons.sync,
                        size: t.iconSize,
                        color: hovered ? t.accent : t.textSecondary),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(l10n.boardSyncedLabel(when()),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hovered ? t.body : t.bodySecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A one-line message under the top bar.
class _Banner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color? fill;
  final VoidCallback? onTap;
  final Widget? action;

  const _Banner({
    required this.icon,
    required this.text,
    required this.color,
    this.fill,
    this.onTap,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final message = Container(
      constraints: BoxConstraints(minHeight: t.controlHeight),
      child: Row(
        children: [
          Icon(icon, size: t.iconSize, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: t.button.copyWith(color: color))),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GlassSurface(
        borderRadius: t.panelRadius,
        fill: fill,
        padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
        child: Row(
          children: [
            Expanded(
              child: onTap == null
                  ? message
                  : Semantics(
                      button: true,
                      child: DeskPressable(
                        onTap: onTap,
                        borderRadius: t.rowRadius,
                        builder: (_, __) => message,
                      ),
                    ),
            ),
            if (action != null) ...[const SizedBox(width: 12), action!],
          ],
        ),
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
    return _Banner(
      icon: Icons.system_update_alt_outlined,
      text: label,
      color: DeskTheme.of(context).accent,
      onTap: canClick ? () => app.installUpdate() : null,
      action: DeskIconButton(
          icon: Icons.close,
          tooltip: l10n.updateDismissTooltip,
          onTap: () => app.dismissUpdate()),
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
    final t = DeskTheme.of(context);
    return _Banner(
      icon: isAuth ? Icons.lock_outline : Icons.cloud_off_outlined,
      text: isAuth
          ? l10n.boardConnAuthExpired
          : (app.statusMessage ?? l10n.boardConnOffline),
      color: isAuth ? t.danger : t.warning,
      fill: isAuth ? t.dangerFill : t.warningFill,
      action: isAuth
          ? DeskButton(
              label: l10n.boardConnReconnect, onTap: () => app.signOut())
          : null,
    );
  }
}

class _TicketsView extends StatelessWidget {
  const _TicketsView();

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth - t.pagePadding * 2 >= t.wideBreakpoint;
        // On a narrow window the filters scroll away with the list; fixed
        // above it they would leave no room for tickets.
        if (!wide) return const _Board(filtersOnTop: true);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  EdgeInsets.fromLTRB(t.pagePadding, t.gap, 0, t.pagePadding),
              child: SizedBox(width: t.filtersWidth, child: const Sidebar()),
            ),
            const Expanded(child: _Board()),
          ],
        );
      },
    );
  }
}

/// All tickets by status, in one scroll view that only builds what shows.
class _Board extends StatelessWidget {
  final bool filtersOnTop;
  const _Board({this.filtersOnTop = false});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final grouped = app.groupedByStatus;
    final attention = grouped['Needs Attention'];

    final sections = [
      for (final s in app.statuses)
        if (grouped.containsKey(s.name)) s,
    ];

    Widget padded(Widget sliver, {double bottom = 0}) => SliverPadding(
          padding: EdgeInsets.fromLTRB(t.gap, 0, t.pagePadding, bottom),
          sliver: sliver,
        );
    Widget header(String title, int count) => padded(
          SliverToBoxAdapter(child: SectionHeader(title: title, count: count)),
          bottom: t.cardGap,
        );

    return VerticalClip(
        child: CustomScrollView(
      clipBehavior: Clip.none,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: t.gap)),
        if (filtersOnTop)
          padded(const SliverToBoxAdapter(child: Sidebar()), bottom: t.gap),
        if (attention != null) ...[
          header(l10n.statusNeedsAttention, attention.length),
          padded(
            SliverList.builder(
              itemCount: attention.length,
              itemBuilder: (_, i) =>
                  TicketTile(ticket: attention[i], alignWithDraggable: true),
            ),
            bottom: t.cardGap,
          ),
        ],
        for (final s in sections) ...[
          header(s.name, grouped[s.name]!.length),
          padded(
            _ReorderableTickets(
                key: ValueKey(s.name),
                status: s.name,
                tickets: grouped[s.name]!),
            bottom: t.cardGap,
          ),
        ],
        if (sections.isEmpty && attention == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(l10n.boardNoTicketsMatch, style: t.bodySecondary),
              ),
            ),
          ),
      ],
    ));
  }
}

class _ReorderableTickets extends StatelessWidget {
  final String status;
  final List<Ticket> tickets;

  const _ReorderableTickets(
      {super.key, required this.status, required this.tickets});

  @override
  Widget build(BuildContext context) => SliverReorderableList(
        itemCount: tickets.length,
        itemBuilder: (_, i) => TicketTile(
            key: ValueKey(tickets[i].key), ticket: tickets[i], dragIndex: i),
        // A dragged card is lifted out of the page, so it brings the Material
        // its text and buttons need.
        proxyDecorator: (child, _, __) =>
            Material(type: MaterialType.transparency, child: child),
        onReorderItem: (oldIndex, newIndex) {
          final list = [...tickets];
          list.insert(newIndex, list.removeAt(oldIndex));
          context.read<AppState>().reorderWithin(status, list);
        },
      );
}
