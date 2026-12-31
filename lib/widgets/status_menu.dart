import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Shows a ticket's status. A click lists the moves Jira allows for it.
class StatusMenu extends StatefulWidget {
  final Ticket ticket;
  const StatusMenu({super.key, required this.ticket});

  @override
  State<StatusMenu> createState() => _StatusMenuState();
}

class _StatusMenuState extends State<StatusMenu> {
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
      child: DeskButton(
        label: ticket.status,
        leading: SizedBox(
          width: t.dotSize,
          height: t.dotSize,
          child: _busy
              ? CircularProgressIndicator(
                  strokeWidth: 1.5, color: t.textSecondary)
              : DecoratedBox(
                  decoration: BoxDecoration(
                      color:
                          t.statusColor(ticket.status, ticket.statusCategory),
                      shape: BoxShape.circle)),
        ),
        trailingIcon: Icons.expand_more,
        onTap: _busy ? null : _open,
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
        Container(
          width: t.dotSize,
          height: t.dotSize,
          decoration: BoxDecoration(
              color: t.statusColor(move.to.name, move.to.category),
              shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Text(move.to.name, style: t.body),
        if (move.needsJira) ...[
          const SizedBox(width: 8),
          Icon(Icons.open_in_new,
              size: t.smallIconSize, color: t.textSecondary),
        ],
      ],
    );
  }
}
