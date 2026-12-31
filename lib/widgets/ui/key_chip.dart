import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

/// A ticket key that opens the ticket in the browser.
class KeyChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const KeyChip({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: AppRadius.br5,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
              color: AppColors.accentSoft, borderRadius: AppRadius.br5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent)),
              const SizedBox(width: 4),
              Icon(Icons.open_in_new, size: 11, color: AppColors.accent),
            ],
          ),
        ),
      );
}
