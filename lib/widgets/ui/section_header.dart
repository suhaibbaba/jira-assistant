import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const SectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Flexible(child: Text(title, style: AppTypography.sectionTitle)),
        const SizedBox(width: 8),
        Text('$count',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text3)),
      ],
    );
  }
}
