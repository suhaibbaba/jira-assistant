import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/screens/settings_screen.dart';
import 'package:triage/services/github_service.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/desk_page.dart';
import 'package:triage/widgets/pull_request_row.dart';
import 'package:triage/widgets/ticket_group.dart';
import 'package:triage/widgets/ui/ui.dart';

class PullRequestsView extends StatelessWidget {
  const PullRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    if (app.githubLogins.isEmpty) return const _ConnectGithub();

    final all = app.pullRequests.where(app.isPullRequestFound).toList();
    List<PullRequest> pick(PrRole role, {bool? needsMe}) => all
        .where((pr) =>
            pr.role == role &&
            (needsMe == null || app.flagsFor(pr).isNotEmpty == needsMe))
        .toList();

    final sections = [
      ('review', l10n.prSectionReview, pick(PrRole.reviewRequested)),
      ('mine', l10n.prSectionMineAction, pick(PrRole.author, needsMe: true)),
      (
        'reviewed',
        l10n.prSectionReviewedAction,
        pick(PrRole.reviewed, needsMe: true)
      ),
      (
        'mine waiting',
        l10n.prSectionMineWaiting,
        pick(PrRole.author, needsMe: false)
      ),
      (
        'reviewed quiet',
        l10n.prSectionReviewedQuiet,
        pick(PrRole.reviewed, needsMe: false)
      ),
    ];

    final t = DeskTheme.of(context);
    Widget padded(Widget child) => SliverToBoxAdapter(
          child: Padding(
            padding:
                EdgeInsets.fromLTRB(t.pageLeft, 0, t.pageRight, t.groupGap),
            child: child,
          ),
        );
    return DeskPage(
      title: l10n.mainPullRequests,
      slivers: [
        for (final MapEntry(key: login, value: error)
            in app.githubErrors.entries)
          padded(DeskBanner(
            icon: Icons.error_outline,
            text: error == GithubError.auth
                ? l10n.prErrorAuth(login)
                : l10n.prErrorOther(login),
            color: t.warning,
            fill: t.warningFill,
          )),
        for (final (id, title, prs) in sections)
          if (prs.isNotEmpty)
            TicketGroup<PullRequest>(
              id: 'pr:$id',
              title: title,
              items: prs,
              rowBuilder: (pr, isLast) => PullRequestRow(
                key: ValueKey(pr.id),
                pr: pr,
                isLast: isLast,
              ),
            ),
        if (app.pullRequestsTruncated)
          padded(Center(child: Text(l10n.prTruncated, style: t.muted))),
      ],
      empty: all.isNotEmpty
          ? null
          : app.isSyncingPullRequests
              ? const CircularProgressIndicator(strokeWidth: 2.5)
              : Text(
                  app.search.trim().isEmpty ? l10n.prEmpty : l10n.searchNothing,
                  textAlign: TextAlign.center,
                  style: t.bodySecondary),
    );
  }
}

class _ConnectGithub extends StatelessWidget {
  const _ConnectGithub();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = DeskTheme.of(context);
    return DeskPage(
      title: l10n.mainPullRequests,
      slivers: const [],
      empty: SizedBox(
        width: 420,
        child: Column(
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
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
