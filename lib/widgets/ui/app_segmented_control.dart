import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class AppSegmentedControl extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool expanded;

  /// Set when the control sits on the navy header.
  final bool onHeader;

  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
    this.expanded = false,
    this.onHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      segments: [
        for (var i = 0; i < options.length; i++)
          ButtonSegment(
              value: i, label: Text(options[i], maxLines: 1, softWrap: false)),
      ],
      selected: {selectedIndex},
      onSelectionChanged: (s) => onSelect(s.first),
      showSelectedIcon: false,
      expandedInsets: expanded ? EdgeInsets.zero : null,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.symmetric(horizontal: expanded ? 4 : 12),
        textStyle: const TextStyle(
            fontFamily: AppTypography.family,
            fontSize: 12,
            fontWeight: FontWeight.w600),
        side: BorderSide(
            color: onHeader ? AppColors.headerControl : AppColors.fieldBorder),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.br8),
        backgroundColor: onHeader ? Colors.transparent : AppColors.surface,
        foregroundColor: onHeader ? AppColors.headerMuted : AppColors.text2,
        selectedBackgroundColor:
            onHeader ? AppColors.onHeader : AppColors.accentSoft,
        selectedForegroundColor: onHeader ? AppColors.header : AppColors.accent,
      ),
    );
  }
}
