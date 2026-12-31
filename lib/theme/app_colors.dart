import 'package:flutter/material.dart';

/// The CodeSonix colors for one brightness: navy and blue from the logo, with
/// its gold kept for things that need attention.
class AppPalette {
  final Color header;
  final Color onHeader;
  final Color headerMuted;
  final Color headerControl;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color gold;
  final Color goldSoft;
  final Color goldText;
  final Color bgContent;
  final Color bgSidebar;
  final Color surface;
  final Color raised;
  final Color track;
  final Color text;
  final Color textBody;
  final Color text2;
  final Color text3;
  final Color separator;
  final Color fieldFill;
  final Color fieldBorder;
  final Color success;
  final Color successText;
  final Color danger;
  final Color errorText;
  final Color errorSurface;
  final Color errorBorder;
  final Color warningText;
  final Color warningSurface;
  final Color review;
  final Color high;
  final Color clarify;
  final Color idle;
  final Color claude;
  final Color dragHandle;

  const AppPalette({
    required this.header,
    required this.onHeader,
    required this.headerMuted,
    required this.headerControl,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.gold,
    required this.goldSoft,
    required this.goldText,
    required this.bgContent,
    required this.bgSidebar,
    required this.surface,
    required this.raised,
    required this.track,
    required this.text,
    required this.textBody,
    required this.text2,
    required this.text3,
    required this.separator,
    required this.fieldFill,
    required this.fieldBorder,
    required this.success,
    required this.successText,
    required this.danger,
    required this.errorText,
    required this.errorSurface,
    required this.errorBorder,
    required this.warningText,
    required this.warningSurface,
    required this.review,
    required this.high,
    required this.clarify,
    required this.idle,
    required this.claude,
    required this.dragHandle,
  });

  static const light = AppPalette(
    header: Color(0xFF08214D),
    onHeader: Color(0xFFFFFFFF),
    headerMuted: Color(0xFFB4C6E6),
    headerControl: Color(0x24FFFFFF),
    accent: Color(0xFF0B5FE8),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x1A0B5FE8),
    gold: Color(0xFFF2A900),
    goldSoft: Color(0xFFFFF3D1),
    goldText: Color(0xFF7A5200),
    bgContent: Color(0xFFEFF3F9),
    bgSidebar: Color(0xFFF8FAFD),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    track: Color(0xFFE3EAF4),
    text: Color(0xFF0A1F44),
    textBody: Color(0xFF2B3D5E),
    text2: Color(0xFF52627E),
    text3: Color(0xFF66748C),
    separator: Color(0xFFD8E0EC),
    fieldFill: Color(0xFFFFFFFF),
    fieldBorder: Color(0xFFB4C1D6),
    success: Color(0xFF1C9A4B),
    successText: Color(0xFF14713A),
    danger: Color(0xFFD92D3A),
    errorText: Color(0xFFB81F2D),
    errorSurface: Color(0xFFFDECEE),
    errorBorder: Color(0xFFF3B9BF),
    warningText: Color(0xFF8F4A00),
    warningSurface: Color(0xFFFFF0DC),
    review: Color(0xFF5B45D6),
    high: Color(0xFFE8710A),
    clarify: Color(0xFF9333B8),
    idle: Color(0xFF5B6B86),
    claude: Color(0xFFA9471F),
    dragHandle: Color(0xFFA3B1C7),
  );

  static const dark = AppPalette(
    header: Color(0xFF040D20),
    onHeader: Color(0xFFEAF1FD),
    headerMuted: Color(0xFF9DB0D0),
    headerControl: Color(0x1FFFFFFF),
    accent: Color(0xFF6BA5FF),
    onAccent: Color(0xFF06142E),
    accentSoft: Color(0x266BA5FF),
    gold: Color(0xFFFFC23D),
    goldSoft: Color(0xFF3A2F12),
    goldText: Color(0xFFFFD77A),
    bgContent: Color(0xFF081633),
    bgSidebar: Color(0xFF0A1B3D),
    surface: Color(0xFF10264F),
    raised: Color(0xFF2A4A82),
    track: Color(0xFF0B1C3E),
    text: Color(0xFFEAF1FD),
    textBody: Color(0xFFD0DCF0),
    text2: Color(0xFFA6B7D4),
    text3: Color(0xFF8C9FBF),
    separator: Color(0xFF1F3A6B),
    fieldFill: Color(0xFF0B1C3E),
    fieldBorder: Color(0xFF3A588F),
    success: Color(0xFF45C97A),
    successText: Color(0xFF6FDD9B),
    danger: Color(0xFFFF7A82),
    errorText: Color(0xFFFF9AA0),
    errorSurface: Color(0xFF40182A),
    errorBorder: Color(0xFF7A2C40),
    warningText: Color(0xFFFFB866),
    warningSurface: Color(0xFF3A2814),
    review: Color(0xFFA99BFF),
    high: Color(0xFFFF9D4D),
    clarify: Color(0xFFDC9BF5),
    idle: Color(0xFFA6B7D4),
    claude: Color(0xFFFFA27F),
    dragHandle: Color(0xFF5876AB),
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
  static Color get headerControl => _p.headerControl;
  static Color get accent => _p.accent;
  static Color get onAccent => _p.onAccent;
  static Color get accentSoft => _p.accentSoft;
  static Color get gold => _p.gold;
  static Color get goldSoft => _p.goldSoft;
  static Color get goldText => _p.goldText;
  static Color get bgContent => _p.bgContent;
  static Color get bgSidebar => _p.bgSidebar;
  static Color get surface => _p.surface;
  static Color get raised => _p.raised;
  static Color get track => _p.track;
  static Color get text => _p.text;
  static Color get textBody => _p.textBody;
  static Color get text2 => _p.text2;
  static Color get text3 => _p.text3;
  static Color get separator => _p.separator;
  static Color get fieldFill => _p.fieldFill;
  static Color get fieldBorder => _p.fieldBorder;
  static Color get success => _p.success;
  static Color get successText => _p.successText;
  static Color get danger => _p.danger;
  static Color get errorText => _p.errorText;
  static Color get errorSurface => _p.errorSurface;
  static Color get errorBorder => _p.errorBorder;
  static Color get warningText => _p.warningText;
  static Color get warningSurface => _p.warningSurface;
  static Color get review => _p.review;
  static Color get high => _p.high;
  static Color get clarify => _p.clarify;
  static Color get idle => _p.idle;
  static Color get claude => _p.claude;
  static Color get dragHandle => _p.dragHandle;

  /// Known names first, then Jira's own category for any other status.
  static Color statusColor(String name, [String category = '']) {
    final n = name.toLowerCase();
    if (n == 'needs attention' || n == 'new') return gold;
    if (n.contains('block')) return danger;
    if (n.contains('clarif') || n.contains('hold') || n.contains('wait')) {
      return clarify;
    }
    if (n.contains('review') || n.contains('qa') || n.contains('test')) {
      return review;
    }
    return switch (category) {
      'new' => idle,
      'done' => success,
      _ => accent,
    };
  }

  static Color priorityColor(String p) => switch (p) {
        'Highest' => danger,
        'High' => high,
        'Medium' => gold,
        'Low' => success,
        'Lowest' => accent,
        _ => text3,
      };

  /// Dark enough for white initials in both themes.
  static Color avatarColor(String seed) {
    const palette = [
      Color(0xFFB45309),
      Color(0xFF15803D),
      Color(0xFF4F46E5),
      Color(0xFF1D63D8),
      Color(0xFF7E3AC8),
      Color(0xFFBE185D),
    ];
    final h = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return palette[h % palette.length];
  }
}
