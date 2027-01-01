import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/screens/needs_you_view.dart';
import 'package:triage/screens/pull_requests_view.dart';
import 'package:triage/screens/tickets_view.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/desk_sidebar.dart';
import 'package:triage/widgets/desk_toolbar.dart';
import 'package:triage/widgets/ui/ui.dart';

/// The main window: the sidebar beside the chosen view.
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final _scaffold = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final view = context.select<AppState, MainView>((app) => app.view);
    final wide = MediaQuery.sizeOf(context).width >= t.wideBreakpoint;
    return Scaffold(
      key: _scaffold,
      backgroundColor: t.pageBase,
      drawer: wide ? null : const DeskSidebar(),
      body: Row(
        children: [
          if (wide) const DeskSidebar(),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      t.pageLeft, t.pageTop, t.pageRight, 0),
                  child: Column(
                    children: [
                      DeskToolbar(
                          onOpenSidebar: wide
                              ? null
                              : () => _scaffold.currentState?.openDrawer()),
                      const _UpdateBar(),
                      const _ConnectionBar(),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (view) {
                    MainView.needsYou => const NeedsYouView(),
                    MainView.tickets => const TicketsView(),
                    MainView.pullRequests => const PullRequestsView(),
                  },
                ),
              ],
            ),
          ),
        ],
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
    return Padding(
      padding: EdgeInsets.only(top: DeskTheme.of(context).gap),
      child: DeskBanner(
        icon: Icons.system_update_alt_outlined,
        text: label,
        color: DeskTheme.of(context).accent,
        onTap: canClick ? () => app.installUpdate() : null,
        action: DeskIconButton(
            icon: Icons.close,
            tooltip: l10n.updateDismissTooltip,
            onTap: () => app.dismissUpdate()),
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
    final t = DeskTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: DeskTheme.of(context).gap),
      child: DeskBanner(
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
      ),
    );
  }
}
