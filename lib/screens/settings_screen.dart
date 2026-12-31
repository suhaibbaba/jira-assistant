import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/services/github_service.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _githubToken = TextEditingController();
  bool _githubBusy = false;
  String? _githubError;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    _email.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _githubToken.dispose();
    super.dispose();
  }

  void _toastSaved() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.settingsSavedToast),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
        width: 220,
      ));
  }

  Future<void> _connectGithub(AppState app) async {
    final l10n = AppLocalizations.of(context);
    final token = _githubToken.text.trim();
    if (token.isEmpty || _githubBusy) return;
    setState(() {
      _githubBusy = true;
      _githubError = null;
    });
    final error = await app.addGithubAccount(token);
    if (!mounted) return;
    setState(() {
      _githubBusy = false;
      _githubError = switch (error) {
        GithubError.none => null,
        GithubError.auth => l10n.settingsGithubErrAuth,
        _ => l10n.settingsGithubErrOther,
      };
    });
    if (error == GithubError.none) {
      _githubToken.clear();
      _toastSaved();
    }
  }

  bool get _canAddMember =>
      _name.text.trim().isNotEmpty && _email.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final s = app.settings;

    return Scaffold(
      backgroundColor: AppColors.bgContent,
      appBar: AppBar(
        title: Text(l10n.settingsTitle,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        shape:
            Border(bottom: BorderSide(color: AppColors.separator, width: 0.5)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          _label(l10n.settingsSectionAppearance),
          _block(children: [
            _segRow(
                l10n.settingsTheme,
                [
                  l10n.settingsThemeSystem,
                  l10n.settingsThemeLight,
                  l10n.settingsThemeDark
                ],
                _themes.indexOf(s.themeMode),
                (i) => app.setThemeMode(_themes[i])),
          ]),
          _label(l10n.settingsSectionAging),
          _block(children: [
            for (final status in app.statuses)
              if (status.category != 'done') _agingRow(app, l10n, status),
          ]),
          _label(l10n.settingsSectionGithub),
          _block(children: [
            _githubTokenRow(app, l10n),
            for (final login in app.githubLogins) _githubRow(app, login),
          ]),
          _label(l10n.settingsSectionTeam),
          _block(children: [
            _addPersonRow(app, l10n),
            for (final m in s.team) _personRow(app, m),
          ]),
          _label(l10n.settingsSectionGeneral),
          _block(children: [
            _stepperRow(l10n.settingsMorningDigestTime, s.morningDigestTime,
                () {}, () {},
                editable: false),
            _segRow(
                l10n.settingsSyncInterval,
                [
                  l10n.settingsSync5m,
                  l10n.settingsSync15m,
                  l10n.settingsSync30m
                ],
                _syncIndex(s.syncIntervalMinutes), (i) {
              s.syncIntervalMinutes = [5, 15, 30][i];
              app.saveSettings();
              _toastSaved();
            }),
            _rowContainer(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.settingsNotifications,
                            style: AppTypography.rowLabel),
                        Text(l10n.settingsNotificationsHint,
                            style: AppTypography.rowHint),
                      ],
                    ),
                  ),
                  AppToggle(
                      value: s.notifications, onChanged: app.setNotifications),
                ],
              ),
            ),
            _segRow(
                l10n.settingsAgingCounts,
                [l10n.settingsBusinessDays, l10n.settingsCalendarDays],
                s.agingUsesBusinessDays ? 0 : 1, (i) {
              s.agingUsesBusinessDays = i == 0;
              app.saveSettings();
              _toastSaved();
            }),
          ]),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () async {
                await app.signOut();
                if (context.mounted) {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                }
              },
              child: Text(l10n.settingsDisconnect,
                  style: TextStyle(color: AppColors.errorText)),
            ),
          ),
        ],
      ),
    );
  }

  static const _themes = ['system', 'light', 'dark'];

  int _syncIndex(int m) => m <= 5 ? 0 : (m <= 15 ? 1 : 2);

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
        child: Text(s, style: AppTypography.overline),
      );

  Widget _block({required List<Widget> children}) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.br10,
          border: Border.all(color: AppColors.separator, width: 0.5),
        ),
        child: Column(children: children),
      );

  Widget _agingRow(AppState app, AppLocalizations l10n, BoardStatus status) {
    final r = app.settings.agingRuleFor(status);
    void change(void Function(StatusAgingRule) apply) {
      apply(app.editableAgingRule(status));
      app.saveSettings();
      _toastSaved();
    }

    return _rowContainer(
      child: Row(
        children: [
          Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                  color: DeskTheme.of(context)
                      .statusColor(status.name, status.category),
                  shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.status,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500)),
                if (status.category == 'new')
                  Text(l10n.settingsAgingNewHint,
                      style: TextStyle(fontSize: 10, color: AppColors.text2)),
              ],
            ),
          ),
          AppToggle(
              value: r.alertEnabled,
              onChanged: (v) => change((r) => r.alertEnabled = v)),
          const SizedBox(width: 12),
          AppStepper(
            value: r.alertEnabled
                ? l10n.settingsDaysShort(r.thresholdDays)
                : l10n.commonEmDash,
            enabled: r.alertEnabled,
            onMinus: () => change(
                (r) => r.thresholdDays = (r.thresholdDays - 1).clamp(1, 30)),
            onPlus: () => change(
                (r) => r.thresholdDays = (r.thresholdDays + 1).clamp(1, 30)),
          ),
        ],
      ),
    );
  }

  Widget _githubTokenRow(AppState app, AppLocalizations l10n) {
    return _rowContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _githubToken,
                  hint: l10n.settingsGithubTokenHint,
                  obscure: true,
                  onSubmitted: (_) => _connectGithub(app),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _githubBusy ? null : () => _connectGithub(app),
                child: Text(l10n.settingsGithubConnect),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_githubError != null)
            Text(_githubError!,
                style: TextStyle(fontSize: 11, color: AppColors.errorText)),
          Wrap(
            spacing: 8,
            children: [
              Text(l10n.settingsGithubHelp, style: AppTypography.rowHint),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => launchUrl(Uri.parse(
                      'https://github.com/settings/tokens/new?scopes=repo')),
                  child: Text(l10n.settingsGithubGetToken,
                      style: TextStyle(fontSize: 10, color: AppColors.accent)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _githubRow(AppState app, String login) {
    return _rowContainer(
      child: Row(
        children: [
          Icon(Icons.merge_type, size: 16, color: AppColors.text2),
          const SizedBox(width: 9),
          Text(login, style: AppTypography.rowLabel),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.close, size: 16, color: AppColors.text3),
            onPressed: () {
              app.removeGithubAccount(login);
              _toastSaved();
            },
          ),
        ],
      ),
    );
  }

  Widget _addPersonRow(AppState app, AppLocalizations l10n) {
    return _rowContainer(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _name,
              style: const TextStyle(fontSize: 12),
              decoration: appInputDecoration(hint: l10n.settingsNameHint),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _email,
              style: const TextStyle(fontSize: 12),
              decoration: appInputDecoration(hint: l10n.settingsEmailHint),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: !_canAddMember
                ? null
                : () {
                    app.addTeamMember(_name.text.trim(), _email.text.trim());
                    _name.clear();
                    _email.clear();
                    _toastSaved();
                  },
            child: Text(l10n.settingsAddMember),
          ),
        ],
      ),
    );
  }

  Widget _personRow(AppState app, TeamMember m) {
    return _rowContainer(
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: DeskTheme.of(context).avatar, shape: BoxShape.circle),
            child: Text(_initials(m.name),
                style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ),
          const SizedBox(width: 9),
          Text(m.name, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 8),
          Text(m.email, style: TextStyle(fontSize: 10, color: AppColors.text2)),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.close, size: 16, color: AppColors.text3),
            onPressed: () {
              app.removeTeamMember(m);
              _toastSaved();
            },
          ),
        ],
      ),
    );
  }

  Widget _stepperRow(
      String label, String value, VoidCallback onMinus, VoidCallback onPlus,
      {bool editable = true}) {
    return _rowContainer(
      child: Row(
        children: [
          Text(label, style: AppTypography.rowLabel),
          const Spacer(),
          AppStepper(
              value: value,
              enabled: editable,
              onMinus: onMinus,
              onPlus: onPlus),
        ],
      ),
    );
  }

  Widget _segRow(String label, List<String> options, int selected,
      ValueChanged<int> onSelect) {
    return _rowContainer(
      child: Row(
        children: [
          Text(label, style: AppTypography.rowLabel),
          const Spacer(),
          AppSegmentedControl(
              options: options, selectedIndex: selected, onSelect: onSelect),
        ],
      ),
    );
  }

  Widget _rowContainer({required Widget child}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: AppColors.separator, width: 0.5)),
        ),
        child: child,
      );

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
