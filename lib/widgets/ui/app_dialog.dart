import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class DialogHint extends StatelessWidget {
  final String text;
  const DialogHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.bodySecondary);
  }
}
