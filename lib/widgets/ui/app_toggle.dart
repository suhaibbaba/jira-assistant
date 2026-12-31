import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

/// A Material switch at the size of this app's rows.
class AppToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppToggle({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 36,
        height: 22,
        child: FittedBox(
          child: Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            inactiveTrackColor: AppColors.track,
          ),
        ),
      );
}
