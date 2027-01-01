import 'package:flutter/material.dart';
import 'package:triage/theme/app_colors.dart';
import 'package:triage/theme/app_dimens.dart';
import 'package:triage/theme/app_typography.dart';
import 'package:triage/theme/desk_theme.dart';

export 'package:triage/theme/app_colors.dart';
export 'package:triage/theme/app_dimens.dart';
export 'package:triage/theme/app_typography.dart';
export 'package:triage/theme/desk_theme.dart';

/// Builds the theme from the colors [AppColors] has applied.
ThemeData buildAppTheme() {
  const dialogShape = RoundedRectangleBorder(borderRadius: AppRadius.br14);
  return ThemeData(
    useMaterial3: true,
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    fontFamily: AppTypography.family,
    extensions: [AppColors.isDark ? DeskTheme.dark : DeskTheme.light],
    scaffoldBackgroundColor: AppColors.bgContent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: AppColors.brightness,
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgContent,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: dialogShape,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.br10,
        side: BorderSide(color: AppColors.separator),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.br8)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: AppColors.text3),
      labelStyle: TextStyle(color: AppColors.text2),
    ),
  );
}
