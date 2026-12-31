import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/ui/app_button.dart';

/// Equal segments on a track, with a thumb that slides to the chosen one.
class AppSegmentedControl extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool expanded;

  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    final radius = BorderRadius.circular(t.controlHeight / 2);
    final last = options.length - 1;
    final control = Container(
      height: t.controlHeight,
      decoration: BoxDecoration(color: t.segmentTrack, borderRadius: radius),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: AnimatedAlign(
                duration: DeskTheme.motion(context),
                curve: Curves.easeOut,
                alignment:
                    Alignment(last == 0 ? 0 : selectedIndex / last * 2 - 1, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / options.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.segmentThumb,
                      borderRadius: radius,
                      boxShadow: [t.segmentShadow],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                for (final (i, label) in options.indexed)
                  Expanded(child: _segment(t, radius, i, label)),
              ],
            ),
          ),
        ],
      ),
    );
    return expanded ? control : IntrinsicWidth(child: control);
  }

  Widget _segment(DeskTheme t, BorderRadius radius, int i, String label) {
    final on = i == selectedIndex;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: DeskPressable(
        onTap: () {
          if (!on) onSelect(i);
        },
        borderRadius: radius,
        builder: (context, hovered) => Container(
          height: t.controlHeight,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: expanded ? 4 : 12),
          child: Text(label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: t.button.copyWith(
                  color: on || hovered ? t.textPrimary : t.textSecondary)),
        ),
      ),
    );
  }
}
