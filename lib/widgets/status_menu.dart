import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/board_status.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';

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
            PopupMenuItem(value: m, height: 36, child: _MenuRow(m)),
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
    final t = widget.ticket;
    final color = AppColors.statusColor(t.status, t.statusCategory);
    return Tooltip(
      message: AppLocalizations.of(context).statusChangeTooltip,
      child: InkWell(
        onTap: _busy ? null : _open,
        borderRadius: AppRadius.br5,
        child: Ink(
          padding: const EdgeInsets.fromLTRB(8, 3, 4, 3),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadius.br5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.status,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text)),
              const SizedBox(width: 2),
              SizedBox(
                width: 14,
                height: 14,
                child: _busy
                    ? Padding(
                        padding: const EdgeInsets.all(2),
                        child: CircularProgressIndicator(
                            strokeWidth: 1.5, color: AppColors.text2))
                    : Icon(Icons.expand_more, size: 14, color: AppColors.text2),
              ),
            ],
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
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
                color: AppColors.statusColor(move.to.name, move.to.category),
                shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(move.to.name,
              style: TextStyle(fontSize: 13, color: AppColors.text)),
          if (move.needsJira) ...[
            const SizedBox(width: 8),
            Icon(Icons.open_in_new, size: 13, color: AppColors.text3),
          ],
        ],
      );
}
