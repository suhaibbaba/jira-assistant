import 'package:flutter/material.dart';

/// One soft light of the page background.
typedef PageGlow = ({Alignment center, double radius, Color color});

/// Every token of the "liquid glass" look. The tickets and pull requests
/// screens read colors, sizes and text styles from here only.
@immutable
class DeskTheme extends ThemeExtension<DeskTheme> {
  // Text
  final Color textPrimary;
  final Color textSecondary;

  // Accent
  final Color accent;
  final Color accentHover;
  final Color onAccent;

  // Page
  final Color pageBase;
  final List<PageGlow> pageGlows;

  // Glass
  final Color glassFill;
  final Color glassBorder;
  final Color glassHighlight;
  final Color cardFill;
  final BoxShadow glassShadow;

  // Buttons
  final Color buttonFill;
  final Color buttonHover;
  final Color buttonBorder;
  final BoxShadow buttonShadow;
  final BoxShadow primaryShadow;

  // Controls
  final Color segmentTrack;
  final Color segmentThumb;
  final BoxShadow segmentShadow;
  final Color keyFill;
  final Color claudeText;
  final Color claudeFill;
  final Color claudeHover;
  final Color avatar;
  final Color onAvatar;
  final Color checkBorder;
  final Color switchOn;
  final Color switchTrack;
  final Color rowHover;
  final Color divider;

  // Meaning
  final Color danger;
  final Color dangerFill;
  final Color warning;
  final Color warningFill;
  final Color success;
  final Color review;

  /// How far dots move towards white, so dark ones still show on dark glass.
  final double dotLift;

  const DeskTheme({
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.pageBase,
    required this.pageGlows,
    required this.glassFill,
    required this.glassBorder,
    required this.glassHighlight,
    required this.cardFill,
    required this.glassShadow,
    required this.buttonFill,
    required this.buttonHover,
    required this.buttonBorder,
    required this.buttonShadow,
    required this.primaryShadow,
    required this.segmentTrack,
    required this.segmentThumb,
    required this.segmentShadow,
    required this.keyFill,
    required this.claudeText,
    required this.claudeFill,
    required this.claudeHover,
    required this.avatar,
    required this.onAvatar,
    required this.checkBorder,
    required this.switchOn,
    required this.switchTrack,
    required this.rowHover,
    required this.divider,
    required this.danger,
    required this.dangerFill,
    required this.warning,
    required this.warningFill,
    required this.success,
    required this.review,
    required this.dotLift,
  });

  // Sizes, the same in both themes.
  double get glassBlur => 28;

  /// Turn off if scrolling stutters: cards then get [cardFill] and no blur.
  bool get blurCards => true;
  double get pagePadding => 16;
  double get gap => 14;
  double get maxContentWidth => 1400;
  double get wideBreakpoint => 900;
  double get filtersWidth => 240;
  double get cardGap => 8;
  double get controlHeight => 28;
  double get pillHeight => 22;
  double get iconSize => 16;
  double get smallIconSize => 13;
  double get checkboxSize => 16;
  double get avatarSize => 22;
  double get dotSize => 8;
  BorderRadius get barRadius => const BorderRadius.all(Radius.circular(28));
  BorderRadius get panelRadius => const BorderRadius.all(Radius.circular(18));
  BorderRadius get cardRadius => const BorderRadius.all(Radius.circular(14));
  BorderRadius get noteRadius => const BorderRadius.all(Radius.circular(12));
  BorderRadius get rowRadius => const BorderRadius.all(Radius.circular(9));

  // Text styles. Each sets its spacing and line height: Material's defaults
  // are wide, and make the text look a size larger than it is.
  TextStyle _text(double size, FontWeight weight, Color color,
          {double spacing = -0.08, double height = 1.3}) =>
      TextStyle(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: spacing,
          height: height,
          color: color);

  TextStyle get body => _text(13, FontWeight.w400, textPrimary);
  TextStyle get bodySecondary => _text(13, FontWeight.w400, textSecondary);
  TextStyle get small => _text(12, FontWeight.w400, textSecondary, spacing: 0);
  TextStyle get appTitle => _text(14, FontWeight.w700, textPrimary);
  TextStyle get heading =>
      _text(18, FontWeight.w700, textPrimary, spacing: -0.4, height: 1.2);
  TextStyle get cardTitle =>
      _text(14, FontWeight.w600, textPrimary, spacing: -0.15, height: 1.35);
  TextStyle get sectionLabel =>
      _text(11, FontWeight.w500, textSecondary, spacing: 0.5);
  TextStyle get pill => _text(12, FontWeight.w400, textPrimary, spacing: 0);
  TextStyle get button => _text(13, FontWeight.w400, textPrimary);
  TextStyle get avatarText => _text(9, FontWeight.w500, onAvatar, spacing: 0);

  static DeskTheme of(BuildContext context) =>
      Theme.of(context).extension<DeskTheme>()!;

  /// For the segmented thumb and hover changes; none when the system asks for
  /// reduced motion.
  static Duration motion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 150);

  static const _toDo = Color(0xFF6B7280);
  static const _clarify = Color(0xFFA855F7);
  static const _inProgress = Color(0xFF3B82F6);
  static const _inReview = Color(0xFF6366F1);
  static const _amber = Color(0xFFF59E0B);
  static const _green = Color(0xFF22C55E);
  static const _red = Color(0xFFDC2626);

  static const _statusColors = {
    'to do': _toDo,
    'need clarification': _clarify,
    'in progress': _inProgress,
    'in review': _inReview,
    'pending staging': Color(0xFF38BDF8),
    'staging validation': Color(0xFF1D4ED8),
    'pending production': Color(0xFF1E3A8A),
    "won't do": _amber,
    'done': _green,
    'needs attention': _amber,
    'new': _amber,
  };

  /// Known names first, then Jira's own category for any other status.
  Color statusColor(String name, [String category = '']) {
    final n = name.toLowerCase().replaceAll('’', "'");
    final color = _statusColors[n] ??
        switch (n) {
          _ when n.contains('block') => _red,
          _
              when n.contains('clarif') ||
                  n.contains('hold') ||
                  n.contains('wait') =>
            _clarify,
          _
              when n.contains('review') ||
                  n.contains('qa') ||
                  n.contains('test') =>
            _inReview,
          _ => switch (category) {
              'new' => _toDo,
              'done' => _green,
              _ => _inProgress,
            },
        };
    return _dot(color);
  }

  Color priorityColor(String priority) => _dot(switch (priority) {
        'Highest' => _red,
        'High' => const Color(0xFFEA580C),
        'Medium' => _amber,
        'Low' => _green,
        'Lowest' => _inProgress,
        _ => _toDo,
      });

  /// A steady color for each project.
  Color projectColor(String key) {
    const palette = [
      Color(0xFFB45309),
      Color(0xFF15803D),
      Color(0xFF4F46E5),
      Color(0xFF1D63D8),
      Color(0xFF7E3AC8),
      Color(0xFFBE185D),
    ];
    final sum = key.codeUnits.fold<int>(0, (a, b) => a + b);
    return _dot(palette[sum % palette.length]);
  }

  Color _dot(Color c) => Color.lerp(c, const Color(0xFFFFFFFF), dotLift)!;

  static const light = DeskTheme(
    textPrimary: Color(0xFF1D1D1F),
    textSecondary: Color(0xFF43434D),
    accent: Color(0xFF0058BC),
    accentHover: Color(0xFF004A9E),
    onAccent: Color(0xFFFFFFFF),
    pageBase: Color(0xFFF0F5FB),
    pageGlows: [
      (center: Alignment(-0.9, -1), radius: 0.6, color: Color(0xFFD5E5FB)),
      (center: Alignment(1, -0.8), radius: 0.5, color: Color(0xFFDCF2F0)),
      (center: Alignment(0.4, 1), radius: 0.55, color: Color(0xFFE0E7FB)),
      (center: Alignment(-0.8, 0.8), radius: 0.45, color: Color(0xFFDDEDF8)),
    ],
    glassFill: Color.from(alpha: 0.55, red: 1, green: 1, blue: 1),
    glassBorder: Color.from(alpha: 0.75, red: 1, green: 1, blue: 1),
    glassHighlight: Color.from(alpha: 0.9, red: 1, green: 1, blue: 1),
    cardFill: Color.from(alpha: 0.7, red: 1, green: 1, blue: 1),
    glassShadow: BoxShadow(
        color: Color(0x24142850), blurRadius: 36, offset: Offset(0, 10)),
    buttonFill: Color.from(alpha: 0.65, red: 1, green: 1, blue: 1),
    buttonHover: Color.from(alpha: 0.92, red: 1, green: 1, blue: 1),
    buttonBorder: Color.from(alpha: 0.85, red: 1, green: 1, blue: 1),
    buttonShadow: BoxShadow(
        color: Color(0x1A142850), blurRadius: 8, offset: Offset(0, 2)),
    primaryShadow: BoxShadow(
        color: Color(0x47003CA0), blurRadius: 18, offset: Offset(0, 6)),
    segmentTrack: Color(0x295A6482),
    segmentThumb: Color(0xFFFFFFFF),
    segmentShadow: BoxShadow(
        color: Color(0x29142850), blurRadius: 10, offset: Offset(0, 2)),
    keyFill: Color(0x1A0058BC),
    claudeText: Color(0xFF9A3412),
    claudeFill: Color(0xCCFFEDDC),
    claudeHover: Color(0xFFFFE3C8),
    avatar: Color(0xFF5B45D6),
    onAvatar: Color(0xFFFFFFFF),
    checkBorder: Color(0xFF7C7C88),
    switchOn: Color(0xFF1F8A4C),
    switchTrack: Color(0xFFA9A9B4),
    rowHover: Color(0x0F142850),
    divider: Color(0x1F142850),
    danger: Color(0xFFB81F2D),
    dangerFill: Color(0xCCFDE4E6),
    warning: Color(0xFF7A4A00),
    warningFill: Color(0xCCFFF0D0),
    success: Color(0xFF14713A),
    review: Color(0xFF5B45D6),
    dotLift: 0,
  );

  static const dark = DeskTheme(
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFC3C8D4),
    accent: Color(0xFF7DB2FF),
    accentHover: Color(0xFFA0C7FF),
    onAccent: Color(0xFF06142E),
    pageBase: Color(0xFF0B1220),
    pageGlows: [
      (center: Alignment(-0.9, -1), radius: 0.6, color: Color(0xFF16294A)),
      (center: Alignment(1, -0.8), radius: 0.5, color: Color(0xFF10302F)),
      (center: Alignment(0.4, 1), radius: 0.55, color: Color(0xFF1B2247)),
      (center: Alignment(-0.8, 0.8), radius: 0.45, color: Color(0xFF12293A)),
    ],
    glassFill: Color.from(alpha: 0.07, red: 1, green: 1, blue: 1),
    glassBorder: Color.from(alpha: 0.12, red: 1, green: 1, blue: 1),
    glassHighlight: Color.from(alpha: 0.2, red: 1, green: 1, blue: 1),
    cardFill: Color.from(alpha: 0.09, red: 1, green: 1, blue: 1),
    glassShadow: BoxShadow(
        color: Color(0x66000000), blurRadius: 36, offset: Offset(0, 10)),
    buttonFill: Color.from(alpha: 0.1, red: 1, green: 1, blue: 1),
    buttonHover: Color.from(alpha: 0.18, red: 1, green: 1, blue: 1),
    buttonBorder: Color.from(alpha: 0.16, red: 1, green: 1, blue: 1),
    buttonShadow: BoxShadow(
        color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
    primaryShadow: BoxShadow(
        color: Color(0x59000000), blurRadius: 18, offset: Offset(0, 6)),
    segmentTrack: Color.from(alpha: 0.1, red: 1, green: 1, blue: 1),
    segmentThumb: Color(0xFF46536E),
    segmentShadow: BoxShadow(
        color: Color(0x4D000000), blurRadius: 10, offset: Offset(0, 2)),
    keyFill: Color(0x297DB2FF),
    claudeText: Color(0xFFFFB892),
    claudeFill: Color(0x33FF9D5C),
    claudeHover: Color(0x4DFF9D5C),
    avatar: Color(0xFF5B45D6),
    onAvatar: Color(0xFFFFFFFF),
    checkBorder: Color(0xFF9A9AA6),
    switchOn: Color(0xFF2E9E5B),
    switchTrack: Color(0xFF5E6373),
    rowHover: Color.from(alpha: 0.07, red: 1, green: 1, blue: 1),
    divider: Color.from(alpha: 0.14, red: 1, green: 1, blue: 1),
    danger: Color(0xFFFFA3A8),
    dangerFill: Color(0x40E5484D),
    warning: Color(0xFFFFD08A),
    warningFill: Color(0x33F59E0B),
    success: Color(0xFF7FE0A5),
    review: Color(0xFFBDB2FF),
    dotLift: 0.3,
  );

  /// The two themes are fixed, so nothing is ever changed in a copy.
  @override
  DeskTheme copyWith() => this;

  /// The app switches themes at once, without a transition.
  @override
  DeskTheme lerp(DeskTheme? other, double t) => t < 0.5 ? this : other ?? this;
}
