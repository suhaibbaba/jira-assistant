import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// A titled list of one-line rows that can be closed, as a sliver. Only the
/// rows on screen are built.
class TicketGroup<T> extends StatefulWidget {
  /// Remembers whether the group is closed.
  final String id;
  final String title;
  final Color? dotColor;
  final List<T> items;

  /// Each row needs a key that stays the same after a sync.
  final Widget Function(T item, bool isLast) rowBuilder;

  /// Something to do with the whole group, at the end of its header.
  final Widget? action;

  /// Set when rows can be dragged into another order; gets the new one.
  final ValueChanged<List<T>>? onReorder;

  TicketGroup({
    required this.id,
    required this.title,
    required this.items,
    required this.rowBuilder,
    this.dotColor,
    this.onReorder,
    this.action,
  }) : super(key: ValueKey(id));

  @override
  State<TicketGroup<T>> createState() => _TicketGroupState<T>();
}

class _TicketGroupState<T> extends State<TicketGroup<T>> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = DeskTheme.of(context);
    final items = widget.items;
    // A search result must not hide in a closed or shortened group.
    final searching = app.search.trim().isNotEmpty;
    final closed =
        !searching && app.settings.collapsedGroups.contains(widget.id);
    final shown = _showAll || searching || items.length <= t.groupLimit
        ? items.length
        : t.groupLimit;
    final hidden = items.length - shown;

    Widget row(int i) =>
        widget.rowBuilder(items[i], hidden == 0 && i == shown - 1);
    final extent = t.rowHeight(app.settings.density);
    final reorder = searching ? null : widget.onReorder;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(t.pageLeft, 0, t.pageRight, t.groupGap),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
            color: t.groupFill,
            borderRadius: closed ? t.groupBarRadius : t.groupRadius),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                title: widget.title,
                dotColor: widget.dotColor,
                count: items.length,
                action: widget.action,
                closed: closed,
                onTap: () => app.toggleGroup(widget.id),
              ),
            ),
            if (!closed)
              if (reorder == null)
                SliverFixedExtentList.builder(
                  itemExtent: extent,
                  itemCount: shown,
                  itemBuilder: (_, i) => row(i),
                )
              else
                SliverReorderableList(
                  itemExtent: extent,
                  itemCount: shown,
                  itemBuilder: (_, i) {
                    final child = row(i);
                    return _RowDragListener(
                        key: child.key, index: i, child: child);
                  },
                  // A dragged row is lifted out of the page, so it brings its
                  // own background.
                  proxyDecorator: (child, _, __) =>
                      Material(color: t.groupFill, child: child),
                  onReorderItem: (from, to) {
                    final list = [...items];
                    list.insert(min(to, list.length - 1), list.removeAt(from));
                    reorder(list);
                  },
                ),
            if (!closed && hidden > 0)
              SliverToBoxAdapter(
                child: _Footer(
                    count: hidden,
                    onTap: () => setState(() => _showAll = true)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final Color? dotColor;
  final int count;
  final Widget? action;
  final bool closed;
  final VoidCallback onTap;

  const _Header({
    required this.title,
    required this.dotColor,
    required this.count,
    required this.action,
    required this.closed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Semantics(
      header: true,
      button: true,
      expanded: !closed,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: closed ? t.groupBarRadius : t.groupRadius,
        builder: (_, __) => Container(
          height: closed ? t.groupBarHeight : t.groupHeaderHeight,
          padding: EdgeInsets.symmetric(horizontal: t.rowPadding),
          child: Row(
            spacing: 8,
            children: [
              Icon(closed ? Icons.chevron_right : Icons.expand_more,
                  size: t.chevron, color: t.textSecondary),
              if (dotColor != null) DeskDot(dotColor!),
              Expanded(
                child: Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.groupTitle),
                    ),
                    Text('$count', style: t.count),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _Footer({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Semantics(
      button: true,
      child: DeskPressable(
        onTap: onTap,
        borderRadius: t.lastRowRadius,
        builder: (_, hovered) => Container(
          height: t.groupFooterHeight,
          padding: EdgeInsets.symmetric(horizontal: t.rowPadding),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
              color: hovered ? t.rowHover : null,
              borderRadius: t.lastRowRadius),
          child: Text(AppLocalizations.of(context).boardShowMore(count),
              style: t.link),
        ),
      ),
    );
  }
}

/// Drags a row from anywhere on it. A mouse that only shakes during a click
/// must still click, so the drag starts later than Flutter's own.
class _RowDragListener extends ReorderableDragStartListener {
  const _RowDragListener(
      {super.key, required super.index, required super.child});

  @override
  MultiDragGestureRecognizer createRecognizer() => _RowDragRecognizer();
}

class _RowDragRecognizer extends MultiDragGestureRecognizer {
  _RowDragRecognizer() : super(debugOwner: null);

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) =>
      _RowDragState(event.position, event.kind, gestureSettings);

  @override
  String get debugDescription => 'row drag';
}

class _RowDragState extends MultiDragPointerState {
  static const _slop = 8.0;

  _RowDragState(super.initialPosition, super.kind, super.gestureSettings);

  @override
  void checkForResolutionAfterMove() {
    if (pendingDelta!.distance > _slop) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) =>
      starter(initialPosition);
}
