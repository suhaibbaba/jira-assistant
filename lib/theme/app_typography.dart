import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:triage/theme/app_colors.dart';

class AppTypography {
  /// The font in assets/fonts, for systems without SF Pro.
  static const bundledFamily = 'Inter';

  static String get family => defaultTargetPlatform == TargetPlatform.macOS
      ? '.AppleSystemUIFont'
      : bundledFamily;

  static TextStyle get heading => TextStyle(
      fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text);

  static TextStyle get appBarTitle =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  static TextStyle get toolbarTitle =>
      TextStyle(fontSize: 13, fontWeight: FontWeight.w600);

  static TextStyle get bannerTitle => TextStyle(
      color: AppColors.goldText, fontSize: 15, fontWeight: FontWeight.w700);

  static TextStyle get dialogTitle =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  static TextStyle get overline => TextStyle(
      fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text3);

  static TextStyle get overlineSmall => TextStyle(
      fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.text3);

  static TextStyle get detailLabel => TextStyle(
      fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.text3);

  static TextStyle get body => TextStyle(fontSize: 13);

  static TextStyle get bodyLong =>
      TextStyle(fontSize: 12, height: 1.45, color: AppColors.textBody);

  static TextStyle get rowLabel => TextStyle(fontSize: 12);

  static TextStyle get bodySecondary =>
      TextStyle(fontSize: 12, color: AppColors.text2);

  static TextStyle get caption =>
      TextStyle(fontSize: 10, color: AppColors.text3);

  static TextStyle get rowHint =>
      TextStyle(fontSize: 10, color: AppColors.text2);

  static TextStyle get mono => TextStyle(
      fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.accent);

  static TextStyle get buttonLabel => TextStyle(
      color: AppColors.onAccent, fontWeight: FontWeight.w700, fontSize: 13);

  static TextStyle get buttonLabelSecondary => TextStyle(
      color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w600);
}
