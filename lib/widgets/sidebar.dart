import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.bgSidebar,
      shape: Border(right: BorderSide(color: AppColors.separator)),
      child: SizedBox(
        width: 220,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          children: [
            _label(l10n.sidebarScopeLabel),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: AppSegmentedControl(
                expanded: true,
                options: [
                  l10n.sidebarMyTickets,
                  l10n.sidebarCreated,
                  l10n.sidebarTeam
                ],
                selectedIndex: app.scope.index,
                onSelect: (i) => app.setScope(ViewScope.values[i]),
              ),
            ),
            const SizedBox(height: 8),
            if (app.scope == ViewScope.team) ...[
              _label(l10n.sidebarTeammates),
              ...app.settings.team.map((m) => _personRow(app, m)),
              const _Divider(),
            ],
            _label(l10n.sidebarShowStatuses),
            for (final s in app.statuses) _statusRow(app, s),
            const _Divider(),
            _label(l10n.sidebarProjects),
            ...app.projectsWithCounts.entries.map(
                (e) => _projectRow(app, e.key, e.value.name, e.value.count)),
          ],
        ),
      ),
    );
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Text(s, style: AppTypography.overline),
      );

  Widget _statusRow(AppState app, BoardStatus s) {
    final on = app.settings.isStatusVisible(s.name, s.category);
    return _row(
      onTap: () => app.toggleStatusVisible(s),
      leading: SizedBox(
        width: 18,
        height: 18,
        child: OverflowBox(
          maxWidth: 32,
          maxHeight: 32,
          child: Checkbox(
            value: on,
            onChanged: (_) => app.toggleStatusVisible(s),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
        ),
      ),
      dotColor: AppColors.statusColor(s.name, s.category),
      label: s.name,
      count: app.statusCounts[s.name] ?? 0,
    );
  }

  Widget _projectRow(AppState app, String key, String name, int count) {
    final hidden = app.settings.hiddenProjectKeys.contains(key);
    return Opacity(
      opacity: hidden ? 0.5 : 1,
      child: _row(
        onTap: () => app.toggleProjectHidden(key),
        dotColor: AppColors.avatarColor(key),
        label: name.isEmpty ? key : name,
        count: count,
        trailing: AppToggle(
            value: !hidden, onChanged: (_) => app.toggleProjectHidden(key)),
      ),
    );
  }

  Widget _personRow(AppState app, TeamMember member) {
    return Opacity(
      opacity: member.visible ? 1 : 0.5,
      child: _row(
        onTap: () => app.toggleTeamMemberVisible(member),
        leading: _avatar(member.name),
        label: member.name,
        trailing: AppToggle(
            value: member.visible,
            onChanged: (_) => app.toggleTeamMemberVisible(member)),
      ),
    );
  }

  Widget _row({
    required VoidCallback onTap,
    Widget? leading,
    Color? dotColor,
    required String label,
    int? count,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.br6,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 8)],
            if (dotColor != null) ...[
              Container(
                  width: 7,
                  height: 7,
                  decoration:
                      BoxDecoration(color: dotColor, shape: BoxShape.circle)),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: AppColors.text)),
            ),
            if (count != null)
              Padding(
                padding: const EdgeInsets.only(left: 6, right: 4),
                child: Text('$count',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text3)),
              ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _avatar(String name) => Container(
        width: 18,
        height: 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.avatarColor(name), shape: BoxShape.circle),
        child: Text(_initials(name),
            style: const TextStyle(
                fontSize: 8, fontWeight: FontWeight.w600, color: Colors.white)),
      );

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Container(
        height: 0.5,
        color: AppColors.separator,
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      );
}
