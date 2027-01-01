import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/screens/digest_screen.dart';
import 'package:triage/screens/settings_screen.dart';
import 'package:triage/screens/time_screen.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/add_attention_dialog.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Sync, new ticket and the other screens, at the top right of every view.
class DeskToolbar extends StatelessWidget {
  /// Opens the sidebar, when it is not beside the page.
  final VoidCallback? onOpenSidebar;
  const DeskToolbar({super.key, this.onOpenSidebar});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    return SizedBox(
      height: t.toolbarHeight,
      child: Row(
        children: [
          if (onOpenSidebar != null) ...[
            if (DeskTheme.hasFloatingWindowButtons)
              SizedBox(width: t.windowButtonsWidth - t.pageLeft),
            DeskIconButton(
                icon: Icons.menu,
                tooltip: l10n.sidebarOpen,
                onTap: onOpenSidebar),
          ],
          const Expanded(
              child: Align(
                  alignment: Alignment.centerRight, child: _SyncButton())),
          SizedBox(width: t.gap),
          Tooltip(
            message: l10n.boardTooltipAddAttention,
            child: DeskButton(
              label: l10n.boardNewTicket,
              icon: Icons.add,
              style: DeskButtonStyle.primary,
              onTap: () => showAddAttentionDialog(context),
            ),
          ),
          SizedBox(width: t.gap),
          Container(
            padding: EdgeInsets.all(t.controlInset),
            decoration:
                BoxDecoration(color: t.groupFill, borderRadius: t.roundRadius),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
          ),
        ],
      ),
    );
  }
}

/// When the last sync was. A click syncs again.
class _SyncButton extends StatelessWidget {
  const _SyncButton();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    final busy = app.isSyncing || app.isSyncingPullRequests;
    String when() {
      final at = app.lastSyncedAt;
      if (at == null) return l10n.boardSyncedNever;
      final d = DateTime.now().difference(at);
      if (d.inMinutes < 1) return l10n.boardSyncedJustNow;
      if (d.inMinutes < 60) return l10n.boardSyncedMinutesAgo(d.inMinutes);
      return l10n.boardSyncedHoursAgo(d.inHours);
    }

    return Tooltip(
      message: l10n.boardSyncNow,
      child: Semantics(
        button: true,
        child: DeskPressable(
          onTap: busy ? null : app.sync,
          borderRadius: t.roundRadius,
          builder: (context, hovered) {
            final color = hovered ? t.accent : t.textSecondary;
            return Container(
              height: t.controlHeight,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: t.rowIcon,
                    child: busy
                        ? Padding(
                            padding: const EdgeInsets.all(1),
                            child: CircularProgressIndicator(
                                strokeWidth: 1.5, color: color))
                        : Icon(Icons.sync, size: t.rowIcon, color: color),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(l10n.boardSyncedLabel(when()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.muted.copyWith(color: color)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
