import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Shows a ticket's status. A click lists the moves Jira allows for it.
class StatusPill extends StatefulWidget {
  final Ticket ticket;
  const StatusPill({super.key, required this.ticket});

  @override
  State<StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<StatusPill> {
  bool _busy = false;

  Future<void> _open() async {
    final app = context.read<AppState>();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final t = widget.ticket;
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    setState(() => _busy = true);
    try {
      final moves = await app.transitionsFor(t);
      if (!mounted) return;
      if (moves == null) return say(l10n.statusLoadFailed);
      if (moves.isEmpty) return say(l10n.statusNoMoves(t.key));

      final box = context.findRenderObject()! as RenderBox;
      final overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      final below =
          box.localToGlobal(Offset(0, box.size.height + 4), ancestor: overlay);
      final choice = await showMenu<StatusTransition>(
        context: context,
        position: RelativeRect.fromLTRB(below.dx, below.dy,
            overlay.size.width - below.dx, overlay.size.height - below.dy),
        items: [
          for (final m in moves)
            PopupMenuItem(value: m, height: 32, child: _MenuRow(m)),
        ],
      );
      if (choice == null) return;
      if (choice.needsJira) {
        say(l10n.statusNeedsJira(choice.to.name));
        await app.openInBrowser(t.key);
        return;
      }
      final error = await app.changeStatus(t, choice);
      say(error == null
          ? l10n.statusChanged(t.key, choice.to.name)
          : l10n.statusChangeFailed(t.key, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final ticket = widget.ticket;
    return Tooltip(
      message: AppLocalizations.of(context).statusChangeTooltip,
      child: Semantics(
        button: true,
        child: DeskPressable(
          onTap: _busy ? null : _open,
          borderRadius: t.roundRadius,
          builder: (context, hovered) => Container(
            height: t.pillHeight,
            constraints: BoxConstraints(maxWidth: t.pillMaxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
                color: t.pillFill,
                borderRadius: t.roundRadius,
                boxShadow: [t.pillShadow]),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_busy)
                  SizedBox.square(
                    dimension: t.pillDot,
                    child: CircularProgressIndicator(
                        strokeWidth: 1.5, color: t.textSecondary),
                  )
                else
                  DeskDot(t.statusColor(ticket.status, ticket.statusCategory),
                      size: t.pillDot),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(ticket.status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hovered
                          ? t.small.copyWith(color: t.accent)
                          : t.small),
                ),
                const SizedBox(width: 3),
                Icon(Icons.expand_more,
                    size: t.pillChevron, color: t.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final StatusTransition move;
  const _MenuRow(this.move);

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DeskDot(t.statusColor(move.to.name, move.to.category)),
        const SizedBox(width: 10),
        Text(move.to.name, style: t.body),
        if (move.needsJira) ...[
          const SizedBox(width: 8),
          Icon(Icons.open_in_new, size: t.rowIcon, color: t.textSecondary),
        ],
      ],
    );
  }
}
