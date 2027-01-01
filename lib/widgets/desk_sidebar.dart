import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// The floating glass panel: search, the views, the filters of the tickets
/// and who is signed in.
class DeskSidebar extends StatelessWidget {
  const DeskSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final showFilters =
        context.select<AppState, bool>((a) => a.view == MainView.tickets);
    return Padding(
      padding: EdgeInsets.all(t.sidebarMargin),
      child: SizedBox(
        width: t.sidebarWidth,
        height: double.infinity,
        child: _Glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: t.blockGap,
            children: [
              if (DeskTheme.hasFloatingWindowButtons)
                SizedBox(
                    height: t.windowButtonsHeight -
                        t.sidebarMargin -
                        t.blockGap / 2),
              const _SearchField(),
              const _Navigation(),
              // The filters only change the tickets.
              Expanded(
                  child: showFilters ? const _Filters() : const SizedBox()),
              const _CurrentUser(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  final Widget child;
  const _Glass({required this.child});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return OuterShadow(
      shadows: t.sidebarShadows,
      borderRadius: t.sidebarRadius,
      child: ClipRRect(
        borderRadius: t.sidebarRadius,
        child: BackdropFilter(
          filter:
              ImageFilter.blur(sigmaX: t.sidebarBlur, sigmaY: t.sidebarBlur),
          child: Container(
            padding: t.sidebarPadding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [t.sidebarTop, t.sidebarBottom],
              ),
              border: Border.all(color: t.sidebarBorder),
              borderRadius: t.sidebarRadius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _text =
      TextEditingController(text: context.read<AppState>().search);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final searching = context.select<AppState, bool>((a) => a.search != '');
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    return Container(
      height: t.fieldHeight,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration:
          BoxDecoration(color: t.controlFill, borderRadius: t.roundRadius),
      child: Row(
        children: [
          Icon(Icons.search, size: t.smallIcon, color: t.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: _text,
              onChanged: app.setSearch,
              style: t.body,
              cursorHeight: t.smallIcon,
              decoration: InputDecoration.collapsed(
                  hintText: l10n.sidebarSearch, hintStyle: t.bodySecondary),
            ),
          ),
          if (searching)
            DeskIconButton(
              icon: Icons.close,
              tooltip: l10n.sidebarSearchClear,
              size: t.rowButtonSize,
              iconSize: t.chevron,
              color: t.textSecondary,
              onTap: () {
                _text.clear();
                app.setSearch('');
              },
            ),
        ],
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    Widget item(MainView view, Widget icon, String label, [int count = 0]) =>
        SidebarNavItem(
          icon: icon,
          label: label,
          count: count,
          selected: app.view == view,
          onTap: () {
            app.setView(view);
            // On a narrow window the sidebar covers the page.
            Scaffold.maybeOf(context)?.closeDrawer();
          },
        );
    return Column(
      children: [
        item(MainView.needsYou, const Icon(Icons.notifications_none),
            l10n.mainNeedsYou, app.needsYou.count),
        item(MainView.tickets, const Icon(Icons.confirmation_number_outlined),
            l10n.mainTickets),
        item(MainView.pullRequests, const PullRequestIcon(),
            l10n.mainPullRequests, app.pullRequestsNeedingMe),
      ],
    );
  }
}

class SidebarNavItem extends StatelessWidget {
  final Widget icon;
  final String label;

  /// Not shown when zero.
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const SidebarNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final color = selected ? t.accent : t.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: t.navRadius,
        builder: (_, hovered) => Container(
          height: t.navHeight,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
              color: selected
                  ? t.controlFill
                  : hovered
                      ? t.rowHover
                      : null,
              borderRadius: t.navRadius),
          child: Row(
            children: [
              IconTheme(
                  data: IconThemeData(size: t.navIcon, color: color),
                  child: icon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.copyWith(
                        color: color,
                        fontWeight: selected ? FontWeight.w500 : null)),
              ),
              if (count > 0) Text('$count', style: t.count),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whose tickets, which statuses, which projects.
class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);

    Widget block(String label, List<Widget> rows) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
              child: Semantics(
                  header: true, child: Text(label, style: t.sectionLabel)),
            ),
            ...rows,
          ],
        );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.blockGap,
        children: [
          block(l10n.sidebarScopeLabel, [
            AppSegmentedControl(
              expanded: true,
              options: [
                l10n.sidebarMyTickets,
                l10n.sidebarCreated,
                l10n.sidebarTeam
              ],
              selectedIndex: app.scope.index,
              onSelect: (i) => app.setScope(ViewScope.values[i]),
            ),
          ]),
          if (app.scope == ViewScope.team && app.settings.team.isNotEmpty)
            block(l10n.sidebarTeammates, [
              for (final m in app.settings.team)
                SidebarFilterRow(
                  checked: m.visible,
                  mark: DeskAvatar(name: m.name, size: t.filterAvatar),
                  label: m.name,
                  onTap: () => app.toggleTeamMemberVisible(m),
                ),
            ]),
          if (app.statuses case final statuses when statuses.isNotEmpty)
            block(l10n.sidebarStatuses, [
              for (final s in statuses)
                SidebarFilterRow(
                  checked: app.settings.isStatusVisible(s.name, s.category),
                  mark: DeskDot(t.statusColor(s.name, s.category)),
                  label: s.name,
                  count: app.statusCounts[s.name] ?? 0,
                  onTap: () => app.toggleStatusVisible(s),
                ),
            ]),
          if (app.projectsWithCounts case final projects
              when projects.isNotEmpty)
            block(l10n.sidebarProjects, [
              for (final MapEntry(:key, :value) in projects.entries)
                SidebarFilterRow(
                  checked: !app.settings.hiddenProjectKeys.contains(key),
                  mark: DeskDot(t.projectColor(key)),
                  label: value.name.isEmpty ? key : value.name,
                  count: value.count,
                  onTap: () => app.toggleProjectHidden(key),
                ),
            ]),
        ],
      ),
    );
  }
}

/// One filter; a click anywhere on it switches it.
class SidebarFilterRow extends StatelessWidget {
  final bool checked;
  final Widget mark;
  final String label;
  final int? count;
  final VoidCallback onTap;

  const SidebarFilterRow({
    super.key,
    required this.checked,
    required this.mark,
    required this.label,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: DeskPressable(
          onTap: onTap,
          borderRadius: t.filterRadius,
          builder: (_, hovered) => Container(
            height: t.filterHeight,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
                color: hovered ? t.rowHover : null,
                borderRadius: t.filterRadius),
            child: Row(
              spacing: 8,
              children: [
                DeskCheckbox(checked),
                mark,
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.filter),
                ),
                if (count != null) Text('$count', style: t.count),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentUser extends StatelessWidget {
  const _CurrentUser();

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final name = context.select<AppState, String>((a) =>
        a.settings.userName.isEmpty ? a.settings.email : a.settings.userName);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          DeskAvatar(name: name, size: t.userAvatar),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.groupTitle),
          ),
        ],
      ),
    );
  }
}
