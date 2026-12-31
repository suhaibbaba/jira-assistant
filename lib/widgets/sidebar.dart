import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// The filters: whose tickets, which statuses, which projects.
class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);

    return GlassSurface(
      borderRadius: t.panelRadius,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label(t, l10n.sidebarScopeLabel),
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
            const SizedBox(height: 14),
            if (app.scope == ViewScope.team) ...[
              _label(t, l10n.sidebarTeammates),
              for (final m in app.settings.team) _personRow(app, t, m),
              _divider(t),
            ],
            _label(t, l10n.sidebarShowStatuses),
            for (final s in app.statuses) _statusRow(app, t, s),
            _divider(t),
            _label(t, l10n.sidebarProjects),
            for (final e in app.projectsWithCounts.entries)
              _projectRow(app, t, e.key, e.value.name, e.value.count),
          ],
        ),
      ),
    );
  }

  Widget _label(DeskTheme t, String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Semantics(
          header: true,
          child:
              Text(s.toUpperCase(), semanticsLabel: s, style: t.sectionLabel),
        ),
      );

  Widget _divider(DeskTheme t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Divider(height: 1, thickness: 1, color: t.divider),
      );

  Widget _statusRow(AppState app, DeskTheme t, BoardStatus s) {
    final on = app.settings.isStatusVisible(s.name, s.category);
    return _FilterRow(
      onTap: () => app.toggleStatusVisible(s),
      checked: on,
      leading: [_CheckCircle(on), _dot(t, t.statusColor(s.name, s.category))],
      label: s.name,
      count: app.statusCounts[s.name] ?? 0,
    );
  }

  Widget _projectRow(
      AppState app, DeskTheme t, String key, String name, int count) {
    final hidden = app.settings.hiddenProjectKeys.contains(key);
    return _FilterRow(
      onTap: () => app.toggleProjectHidden(key),
      toggled: !hidden,
      leading: [_dot(t, t.projectColor(key))],
      label: name.isEmpty ? key : name,
      count: count,
    );
  }

  Widget _personRow(AppState app, DeskTheme t, TeamMember member) {
    return _FilterRow(
      onTap: () => app.toggleTeamMemberVisible(member),
      toggled: member.visible,
      leading: [
        CircleAvatar(
          radius: t.avatarSize / 2,
          backgroundColor: t.avatar,
          child: ExcludeSemantics(
              child: Text(_initials(member.name), style: t.avatarText)),
        ),
      ],
      label: member.name,
    );
  }

  Widget _dot(DeskTheme t, Color color) => Container(
      width: t.dotSize,
      height: t.dotSize,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

/// One filter. The whole row switches it: [checked] rows show a checkbox among
/// their [leading] widgets, [toggled] rows get a switch at the end.
class _FilterRow extends StatelessWidget {
  final VoidCallback onTap;
  final bool? checked;
  final bool? toggled;
  final List<Widget> leading;
  final String label;
  final int? count;

  const _FilterRow({
    required this.onTap,
    required this.leading,
    required this.label,
    this.checked,
    this.toggled,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final off = toggled == false;
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        toggled: toggled,
        child: InkWell(
          onTap: onTap,
          borderRadius: t.rowRadius,
          hoverColor: t.rowHover,
          focusColor: t.keyFill,
          hoverDuration: DeskTheme.motion(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.controlHeight),
            child: Row(
              children: [
                for (final w in leading) ...[w, const SizedBox(width: 8)],
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: off ? t.bodySecondary : t.body),
                ),
                if (count != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text('$count', style: t.small),
                  ),
                if (toggled case final on?) ...[
                  const SizedBox(width: 8),
                  // The row already does the same for the keyboard and for
                  // screen readers.
                  ExcludeFocus(
                    child: ExcludeSemantics(
                      child: AppToggle(value: on, onChanged: (_) => onTap()),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  final bool checked;
  const _CheckCircle(this.checked);

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Container(
      width: t.checkboxSize,
      height: t.checkboxSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? t.accent : null,
        border: checked ? null : Border.all(color: t.checkBorder, width: 1.5),
      ),
      child: checked ? Icon(Icons.check, size: 11, color: t.onAccent) : null,
    );
  }
}
