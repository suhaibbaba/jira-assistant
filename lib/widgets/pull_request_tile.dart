import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:triage/models/pull_request.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/widgets/ask_claude_dialog.dart';
import 'package:triage/widgets/pull_request_card.dart';

/// A [PullRequestCard] connected to the app.
class PullRequestTile extends StatelessWidget {
  final PullRequest pr;
  const PullRequestTile({super.key, required this.pr});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return PullRequestCard(
      pr: pr,
      seenAt: app.seenAt(pr.id),
      onOpen: () => app.openPullRequest(pr),
      onAskClaude: () => askClaudeAboutPullRequest(context, pr),
      onOpenTicket: app.openInBrowser,
    );
  }
}
