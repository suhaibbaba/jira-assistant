import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/screens/settings_screen.dart';
import 'package:triage/services/github_service.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/pull_request_card.dart';
import 'package:triage/widgets/ui/ui.dart';

class PullRequestsView extends StatelessWidget {
  const PullRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    if (app.githubLogins.isEmpty) return const _ConnectGithub();

    final all = app.pullRequests;
    List<PullRequest> pick(PrRole role, {bool? needsMe}) => all
        .where((pr) =>
            pr.role == role &&
            (needsMe == null || app.flagsFor(pr).isNotEmpty == needsMe))
        .toList();

    final sections = [
      (l10n.prSectionReview, pick(PrRole.reviewRequested)),
      (l10n.prSectionMineAction, pick(PrRole.author, needsMe: true)),
      (l10n.prSectionReviewedAction, pick(PrRole.reviewed, needsMe: true)),
      (l10n.prSectionMineWaiting, pick(PrRole.author, needsMe: false)),
      (l10n.prSectionReviewedQuiet, pick(PrRole.reviewed, needsMe: false)),
    ];

    final t = DeskTheme.of(context);
    final rows = <Widget>[
      for (final MapEntry(key: login, value: error) in app.githubErrors.entries)
        Padding(
          padding: EdgeInsets.only(bottom: t.cardGap),
          child: GlassSurface(
            borderRadius: t.panelRadius,
            fill: t.warningFill,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Text(
                error == GithubError.auth
                    ? l10n.prErrorAuth(login)
                    : l10n.prErrorOther(login),
                style: t.button.copyWith(color: t.warning)),
          ),
        ),
      for (final (title, prs) in sections)
        if (prs.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(bottom: t.cardGap),
            child: SectionHeader(title: title, count: prs.length),
          ),
          for (final pr in prs)
            PullRequestCard(
              key: ValueKey(pr.id),
              pr: pr,
              seenAt: app.seenAt(pr.id),
              onOpen: () => app.openPullRequest(pr),
              onAskClaude: () => askClaudeAboutPullRequest(context, pr),
              onOpenTicket: app.openInBrowser,
            ),
          SizedBox(height: t.cardGap),
        ],
      if (all.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Center(
            child: app.isSyncingPullRequests
                ? const CircularProgressIndicator(strokeWidth: 2.5)
                : Text(l10n.prEmpty,
                    textAlign: TextAlign.center, style: t.bodySecondary),
          ),
        ),
      if (app.pullRequestsTruncated)
        Center(child: Text(l10n.prTruncated, style: t.small)),
    ];

    return VerticalClip(
        child: ListView.builder(
      clipBehavior: Clip.none,
      padding: EdgeInsets.fromLTRB(t.pagePadding, t.gap, t.pagePadding, t.gap),
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i],
    ));
  }
}

class _ConnectGithub extends StatelessWidget {
  const _ConnectGithub();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.pagePadding),
        child: SizedBox(
          width: 420,
          child: GlassSurface(
            borderRadius: t.panelRadius,
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.prConnectTitle,
                    textAlign: TextAlign.center, style: t.cardTitle),
                const SizedBox(height: 8),
                Text(l10n.prConnectBody,
                    textAlign: TextAlign.center, style: t.bodySecondary),
                const SizedBox(height: 20),
                DeskButton(
                  label: l10n.prConnectButton,
                  style: DeskButtonStyle.primary,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
