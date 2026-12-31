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
      (l10n.prSectionReview, AppColors.review, pick(PrRole.reviewRequested)),
      (
        l10n.prSectionMineAction,
        AppColors.danger,
        pick(PrRole.author, needsMe: true)
      ),
      (
        l10n.prSectionReviewedAction,
        AppColors.gold,
        pick(PrRole.reviewed, needsMe: true)
      ),
      (
        l10n.prSectionMineWaiting,
        AppColors.accent,
        pick(PrRole.author, needsMe: false)
      ),
      (
        l10n.prSectionReviewedQuiet,
        AppColors.text3,
        pick(PrRole.reviewed, needsMe: false)
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      children: [
        for (final MapEntry(key: login, value: error)
            in app.githubErrors.entries)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                color: AppColors.warningSurface, borderRadius: AppRadius.br8),
            child: Text(
                error == GithubError.auth
                    ? l10n.prErrorAuth(login)
                    : l10n.prErrorOther(login),
                style: TextStyle(fontSize: 12, color: AppColors.warningText)),
          ),
        for (final (title, color, prs) in sections)
          if (prs.isNotEmpty) ...[
            SectionHeader(title: title, count: prs.length, color: color),
            const SizedBox(height: 10),
            for (final pr in prs)
              PullRequestCard(
                key: ValueKey(pr.id),
                pr: pr,
                seenAt: app.seenAt(pr.id),
                onOpen: () => app.openPullRequest(pr),
                onAskClaude: () => askClaudeAboutPullRequest(context, pr),
                onOpenTicket: app.openInBrowser,
              ),
            const SizedBox(height: 10),
          ],
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Center(
              child: app.isSyncingPullRequests
                  ? const CircularProgressIndicator(strokeWidth: 2.5)
                  : Text(l10n.prEmpty,
                      style: TextStyle(color: AppColors.text2, fontSize: 14)),
            ),
          ),
        if (app.pullRequestsTruncated)
          Center(child: Text(l10n.prTruncated, style: AppTypography.caption)),
      ],
    );
  }
}

class _ConnectGithub extends StatelessWidget {
  const _ConnectGithub();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.prConnectTitle, style: AppTypography.sectionTitle),
            const SizedBox(height: 6),
            Text(l10n.prConnectBody,
                textAlign: TextAlign.center,
                style: AppTypography.bodySecondary),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.prConnectButton,
              fullWidth: false,
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
