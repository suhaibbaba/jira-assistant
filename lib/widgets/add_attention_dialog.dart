import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/person_field.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Adds a ticket someone sent me to the list.
Future<void> showAddAttentionDialog(BuildContext context) async {
  final entry = await showDialog<({String key, String sender})>(
    context: context,
    builder: (_) => const _AddAttentionDialog(),
  );
  if (entry == null || !context.mounted) return;
  final ok =
      await context.read<AppState>().addAttention(entry.key, entry.sender);
  if (context.mounted && !ok) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text(AppLocalizations.of(context).boardTicketNotFound(entry.key))));
  }
}

/// Asks for a ticket and who sent it. Both are needed before it can be added.
class _AddAttentionDialog extends StatefulWidget {
  const _AddAttentionDialog();

  @override
  State<_AddAttentionDialog> createState() => _AddAttentionDialogState();
}

class _AddAttentionDialogState extends State<_AddAttentionDialog> {
  final _key = TextEditingController();
  final _sender = TextEditingController();

  /// Fields that were left or changed; only those may show an error.
  final _touched = <TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final field in [_key, _sender]) {
      var before = '';
      field.addListener(() {
        if (field.text == before) return;
        before = field.text;
        // A lone "@" is someone about to pick a person, not a mistake yet.
        setState(() => field.text.trim() == '@'
            ? _touched.remove(field)
            : _touched.add(field));
      });
    }
  }

  @override
  void dispose() {
    _key.dispose();
    _sender.dispose();
    super.dispose();
  }

  bool _isEmpty(TextEditingController field) =>
      PersonField.nameIn(field.text).isEmpty;

  bool get _complete => !_isEmpty(_key) && !_isEmpty(_sender);

  String? _errorFor(TextEditingController field, String error) =>
      _touched.contains(field) && _isEmpty(field) ? error : null;

  void _submit() {
    if (!_complete) {
      setState(() => _touched.addAll([_key, _sender]));
      return;
    }
    Navigator.of(context)
        .pop((key: _key.text.trim(), sender: PersonField.nameIn(_sender.text)));
  }

  /// Marks [field] as touched once the cursor leaves it.
  Widget _watch(TextEditingController field, Widget child) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) {
          if (!focused) setState(() => _touched.add(field));
        },
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.boardAddDialogTitle, style: AppTypography.dialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DialogHint(l10n.boardAddDialogHint),
          const SizedBox(height: 12),
          _watch(
            _key,
            AppTextField(
              controller: _key,
              label: l10n.boardAddTicketKeyLabel,
              hint: l10n.boardAddTicketKeyHint,
              labelAbove: true,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              errorText: _errorFor(_key, l10n.boardAddTicketKeyRequired),
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 14),
          _watch(
            _sender,
            PersonField(
              controller: _sender,
              label: l10n.boardAddSentByLabel,
              errorText: _errorFor(_sender, l10n.boardAddSentByRequired),
              onSubmitted: _submit,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: _complete ? _submit : null, child: Text(l10n.commonAdd)),
      ],
    );
  }
}
