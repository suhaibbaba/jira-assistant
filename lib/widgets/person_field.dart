import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/models/person.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// A name, typed freely or picked from the people in Jira after an "@".
/// With [onPicked] only a pick counts, and the field empties for the next one.
class PersonField extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final VoidCallback? onSubmitted;
  final ValueChanged<Person>? onPicked;

  /// Narrows down who is offered.
  final bool Function(Person)? where;

  const PersonField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.onSubmitted,
    this.onPicked,
    this.where,
    this.errorText,
  });

  /// The name in [text], without the "@" of an unfinished search.
  static String nameIn(String text) =>
      text.trim().replaceFirst(RegExp('^@'), '').trim();

  /// The people an "@" search finds: every typed word starts one of the words
  /// in the name.
  static Iterable<Person> matches(Iterable<Person> people, String text) {
    if (!text.trimLeft().startsWith('@')) return const [];
    final typed = nameIn(text).toLowerCase().split(RegExp(r'\s+'));
    return people.where((person) {
      final words = person.name.toLowerCase().split(RegExp(r'\s+'));
      return typed.every((t) => words.any((w) => w.startsWith(t)));
    });
  }

  @override
  State<PersonField> createState() => _PersonFieldState();
}

class _PersonFieldState extends State<PersonField> {
  static const _rowHeight = 34.0;

  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Asked for now, so that the list is there by the time "@" is typed.
    context.read<AppState>().loadPeople();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return RawAutocomplete<Person>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (value) async => value.text.trimLeft().startsWith('@')
          ? PersonField.matches(
              (await app.loadPeople()).where(widget.where ?? (_) => true),
              value.text)
          : const [],
      displayStringForOption: (person) => person.name,
      onSelected: (person) {
        final onPicked = widget.onPicked;
        if (onPicked == null) return;
        widget.controller.clear();
        onPicked(person);
      },
      fieldViewBuilder: (context, controller, focus, choose) => AppTextField(
        controller: controller,
        focusNode: focus,
        label: widget.label,
        hint: widget.hint ?? AppLocalizations.of(context).boardAddSentByHint,
        labelAbove: true,
        errorText: widget.errorText,
        onSubmitted: (_) {
          final before = controller.text;
          choose();
          // Enter on a highlighted person only picks them.
          if (controller.text == before) {
            widget.onSubmitted?.call();
          } else {
            focus.requestFocus();
          }
        },
      ),
      optionsViewBuilder: (context, choose, people) {
        final highlighted = AutocompleteHighlightedOption.of(context);
        final list = people.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            color: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.br8,
              side: BorderSide(color: AppColors.separator),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _rowHeight * 6),
              child: _PeopleList(
                people: list,
                highlighted: highlighted,
                rowHeight: _rowHeight,
                onChoose: choose,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PeopleList extends StatefulWidget {
  final List<Person> people;
  final int highlighted;
  final double rowHeight;
  final ValueChanged<Person> onChoose;

  const _PeopleList({
    required this.people,
    required this.highlighted,
    required this.rowHeight,
    required this.onChoose,
  });

  @override
  State<_PeopleList> createState() => _PeopleListState();
}

class _PeopleListState extends State<_PeopleList> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(_PeopleList old) {
    super.didUpdateWidget(old);
    if (old.highlighted == widget.highlighted) return;
    // Keeps the person chosen with the arrow keys in view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      final top = widget.highlighted * widget.rowHeight;
      final lowest = top + widget.rowHeight - position.viewportDimension;
      if (position.pixels > top) {
        position.jumpTo(top);
      } else if (position.pixels < lowest) {
        position.jumpTo(lowest);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
        controller: _scroll,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemExtent: widget.rowHeight,
        itemCount: widget.people.length,
        itemBuilder: (_, i) => InkWell(
          onTap: () => widget.onChoose(widget.people[i]),
          child: Container(
            color: i == widget.highlighted ? AppColors.accentSoft : null,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: Text(widget.people[i].name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: AppColors.text)),
          ),
        ),
      );
}
