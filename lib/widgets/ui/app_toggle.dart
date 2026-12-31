import 'package:flutter/cupertino.dart';
import 'package:triage/theme/desk_theme.dart';

class AppToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppToggle({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return SizedBox(
      width: 32,
      height: 21,
      child: FittedBox(
        child: CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: t.switchOn,
          inactiveTrackColor: t.switchTrack,
        ),
      ),
    );
  }
}
