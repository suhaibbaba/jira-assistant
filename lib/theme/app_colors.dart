import 'package:flutter/material.dart';

/// The CodeSonix colors for one brightness: navy and blue from the logo, with
/// its gold kept for things that need attention.
class AppPalette {
  final Color header;
  final Color onHeader;
  final Color headerMuted;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color goldSoft;
  final Color goldText;
  final Color bgContent;
  final Color surface;
  final Color track;
  final Color text;
  final Color textBody;
  final Color text2;
  final Color text3;
  final Color separator;
  final Color fieldFill;
  final Color fieldBorder;
  final Color errorText;
  final Color errorSurface;
  final Color errorBorder;
  final Color warningText;

  const AppPalette({
    required this.header,
    required this.onHeader,
    required this.headerMuted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.goldSoft,
    required this.goldText,
    required this.bgContent,
    required this.surface,
    required this.track,
    required this.text,
    required this.textBody,
    required this.text2,
    required this.text3,
    required this.separator,
    required this.fieldFill,
    required this.fieldBorder,
    required this.errorText,
    required this.errorSurface,
    required this.errorBorder,
    required this.warningText,
  });

  static const light = AppPalette(
    header: Color(0xFF08214D),
    onHeader: Color(0xFFFFFFFF),
    headerMuted: Color(0xFFB4C6E6),
    accent: Color(0xFF0B5FE8),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x1A0B5FE8),
    goldSoft: Color(0xFFFFF3D1),
    goldText: Color(0xFF7A5200),
    bgContent: Color(0xFFEFF3F9),
    surface: Color(0xFFFFFFFF),
    track: Color(0xFFE3EAF4),
    text: Color(0xFF0A1F44),
    textBody: Color(0xFF2B3D5E),
    text2: Color(0xFF52627E),
    text3: Color(0xFF66748C),
    separator: Color(0xFFD8E0EC),
    fieldFill: Color(0xFFFFFFFF),
    fieldBorder: Color(0xFFB4C1D6),
    errorText: Color(0xFFB81F2D),
    errorSurface: Color(0xFFFDECEE),
    errorBorder: Color(0xFFF3B9BF),
    warningText: Color(0xFF8F4A00),
  );

  static const dark = AppPalette(
    header: Color(0xFF040D20),
    onHeader: Color(0xFFEAF1FD),
    headerMuted: Color(0xFF9DB0D0),
    accent: Color(0xFF6BA5FF),
    onAccent: Color(0xFF06142E),
    accentSoft: Color(0x266BA5FF),
    goldSoft: Color(0xFF3A2F12),
    goldText: Color(0xFFFFD77A),
    bgContent: Color(0xFF081633),
    surface: Color(0xFF10264F),
    track: Color(0xFF0B1C3E),
    text: Color(0xFFEAF1FD),
    textBody: Color(0xFFD0DCF0),
    text2: Color(0xFFA6B7D4),
    text3: Color(0xFF8C9FBF),
    separator: Color(0xFF1F3A6B),
    fieldFill: Color(0xFF0B1C3E),
    fieldBorder: Color(0xFF3A588F),
    errorText: Color(0xFFFF9AA0),
    errorSurface: Color(0xFF40182A),
    errorBorder: Color(0xFF7A2C40),
    warningText: Color(0xFFFFB866),
  );
}

/// The colors in use now. [apply] switches them; the app root then rebuilds
/// every widget, so these must not be stored in fields or constants.
class AppColors {
  static AppPalette _p = AppPalette.light;
  static Brightness _brightness = Brightness.light;

  static Brightness get brightness => _brightness;
  static bool get isDark => _brightness == Brightness.dark;

  static void apply(Brightness b) {
    _brightness = b;
    _p = b == Brightness.dark ? AppPalette.dark : AppPalette.light;
  }

  static Color get header => _p.header;
  static Color get onHeader => _p.onHeader;
  static Color get headerMuted => _p.headerMuted;
  static Color get accent => _p.accent;
  static Color get onAccent => _p.onAccent;
  static Color get accentSoft => _p.accentSoft;
  static Color get goldSoft => _p.goldSoft;
  static Color get goldText => _p.goldText;
  static Color get bgContent => _p.bgContent;
  static Color get surface => _p.surface;
  static Color get track => _p.track;
  static Color get text => _p.text;
  static Color get textBody => _p.textBody;
  static Color get text2 => _p.text2;
  static Color get text3 => _p.text3;
  static Color get separator => _p.separator;
  static Color get fieldFill => _p.fieldFill;
  static Color get fieldBorder => _p.fieldBorder;
  static Color get errorText => _p.errorText;
  static Color get errorSurface => _p.errorSurface;
  static Color get errorBorder => _p.errorBorder;
  static Color get warningText => _p.warningText;
}
