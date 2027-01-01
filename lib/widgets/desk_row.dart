import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/ui.dart';

/// Which optional columns fit, from the width of the window. Read once per
/// row, which is cheaper than measuring each one.
class RowColumns {
  final bool type;
  final bool project;
  final bool notes;
  const RowColumns._(
      {required this.type, required this.project, required this.notes});

  factory RowColumns.of(BuildContext context) {
    final t = DeskTheme.of(context);
    final window = MediaQuery.sizeOf(context).width;
    final sidebar =
        window >= t.wideBreakpoint ? t.sidebarWidth + t.sidebarMargin * 2 : 0;
    final list = window - sidebar - t.pageLeft - t.pageRight;
    return RowColumns._(
      type: list >= t.typeBreakpoint,
      project: list >= t.projectBreakpoint,
      notes: list >= t.typeBreakpoint,
    );
  }
}

/// One line of a list: a divider, a hover fill and evenly spaced cells.
class DeskRow extends StatelessWidget {
  final VoidCallback onTap;
  final bool isLast;
  final List<Widget> children;

  const DeskRow({
    super.key,
    required this.onTap,
    required this.isLast,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final radius = isLast ? t.lastRowRadius : BorderRadius.zero;
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: t.rowPadding),
      child: Row(spacing: t.gap, children: children),
    );
    return SizedBox(
      height: t.rowHeight(
          context.select<AppState, RowDensity>((a) => a.settings.density)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 1, child: ColoredBox(color: t.divider)),
          Expanded(
            child: Semantics(
              button: true,
              child: DeskPressable(
                onTap: onTap,
                borderRadius: radius,
                builder: (_, hovered) => DecoratedBox(
                  decoration: BoxDecoration(
                      color: hovered ? t.rowHover : null, borderRadius: radius),
                  child: content,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The blue key at the start of a row.
class RowKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const RowKey({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return SizedBox(
      width: t.keyWidth,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          link: true,
          child: DeskPressable(
            onTap: onTap,
            borderRadius: t.filterRadius,
            hitPadding: const EdgeInsets.symmetric(vertical: 4),
            // A very long key gets smaller; cut off it would say nothing.
            builder: (_, hovered) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label,
                  maxLines: 1,
                  softWrap: false,
                  style: hovered
                      ? t.link.copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: t.accent)
                      : t.link),
            ),
          ),
        ),
      ),
    );
  }
}

class RowTitle extends StatelessWidget {
  final String text;
  const RowTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DeskTheme.of(context).rowTitle(
              context.select<AppState, RowDensity>((a) => a.settings.density)),
        ),
      );
}

/// A short age, right-aligned. A wide one reaches into the gap before it, so
/// the column stays straight.
class RowAge extends StatelessWidget {
  final String age;
  final String tooltip;
  final bool highlight;
  const RowAge(this.age,
      {super.key, required this.tooltip, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final text = Text(age,
        maxLines: 1,
        softWrap: false,
        style: highlight ? t.count.copyWith(color: t.warning) : t.count);
    return SizedBox(
      width: t.ageWidth,
      height: t.pillHeight,
      child: OverflowBox(
        alignment: Alignment.centerRight,
        minWidth: 0,
        minHeight: 0,
        maxWidth: t.ageWidth + t.gap,
        child: age.isEmpty ? null : Tooltip(message: tooltip, child: text),
      ),
    );
  }
}

/// A small icon that says more when pointed at, with an optional count.
class RowNote extends StatelessWidget {
  final Widget icon;
  final int? count;
  final String tooltip;
  final VoidCallback? onTap;

  const RowNote({
    super.key,
    required this.icon,
    required this.tooltip,
    this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        icon,
        if (count != null)
          Text('$count', style: t.count.copyWith(color: t.accent)),
      ],
    );
    return Tooltip(
      message: tooltip,
      constraints: const BoxConstraints(maxWidth: 420),
      child: onTap == null
          ? content
          : Semantics(
              button: true,
              child: DeskPressable(
                onTap: onTap,
                borderRadius: t.filterRadius,
                hitPadding: const EdgeInsets.symmetric(vertical: 5),
                builder: (_, __) => content,
              ),
            ),
    );
  }
}

class RowAskClaude extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  const RowAskClaude({super.key, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return DeskIconButton(
      icon: Icons.auto_awesome_outlined,
      tooltip: tooltip,
      onTap: onTap,
      size: t.rowButtonSize,
      iconSize: t.rowIcon,
      color: t.claudeText,
      fill: t.claudeFill,
      hoverFill: t.claudeHover,
    );
  }
}
