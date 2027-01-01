import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:triage/models/settings.dart';

/// Every color, size, radius and text style of the main window. Widgets read
/// them from here and hold no values of their own.
@immutable
class DeskTheme extends ThemeExtension<DeskTheme> {
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color pageBase;
  final Color groupFill;
  final Color divider;
  final Color rowHover;
  final Color sidebarTop;
  final Color sidebarBottom;
  final Color sidebarBorder;
  final Color controlFill;
  final Color segmentThumb;
  final Color pillFill;
  final Color toolbarIcon;
  final Color keyFill;
  final Color claudeText;
  final Color claudeFill;
  final Color claudeHover;
  final Color avatar;
  final Color onAvatar;
  final Color checkBorder;
  final Color switchOn;
  final Color switchTrack;
  final Color danger;
  final Color dangerFill;
  final Color warning;
  final Color warningFill;
  final Color success;
  final Color review;

  /// How far dots move towards white, so dark ones still show on dark fills.
  final double dotLift;

  const DeskTheme({
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.pageBase,
    required this.groupFill,
    required this.divider,
    required this.rowHover,
    required this.sidebarTop,
    required this.sidebarBottom,
    required this.sidebarBorder,
    required this.controlFill,
    required this.segmentThumb,
    required this.pillFill,
    required this.toolbarIcon,
    required this.keyFill,
    required this.claudeText,
    required this.claudeFill,
    required this.claudeHover,
    required this.avatar,
    required this.onAvatar,
    required this.checkBorder,
    required this.switchOn,
    required this.switchTrack,
    required this.danger,
    required this.dangerFill,
    required this.warning,
    required this.warningFill,
    required this.success,
    required this.review,
    required this.dotLift,
  });

  // Shell
  double get sidebarWidth => 240;
  double get sidebarMargin => 8;
  EdgeInsets get sidebarPadding => const EdgeInsets.fromLTRB(10, 14, 10, 12);
  double get sidebarBlur => 30;

  /// Room for the macOS window buttons, which float over the page.
  double get windowButtonsHeight => 28;
  double get windowButtonsWidth => 72;

  /// Narrower windows show the sidebar on demand instead of beside the list.
  double get wideBreakpoint => 900;
  double get pageLeft => 20;
  double get pageRight => 28;
  double get pageTop => 14;
  double get pageBottom => 24;
  double get blockGap => 12;

  // Controls
  double get gap => 10;
  double get toolbarHeight => 30;
  double get controlHeight => 28;
  double get fieldHeight => 30;
  double get navHeight => 30;
  double get filterHeight => 24;
  double get segmentHeight => 22;
  double get controlInset => 2;
  double get toolButtonSize => 26;
  double get rowButtonSize => 24;
  double get pillHeight => 22;

  // Icons and marks
  double get navIcon => 16;
  double get toolIcon => 15;
  double get smallIcon => 14;
  double get rowIcon => 13;
  double get chevron => 12;
  double get pillChevron => 10;
  double get checkboxSize => 13;
  double get dotSize => 7;
  double get pillDot => 6;
  double get typeMark => 8;
  double get rowAvatar => 18;
  double get filterAvatar => 16;
  double get userAvatar => 30;

  // Ticket list
  double get groupGap => 8;
  double get groupHeaderHeight => 36;
  double get groupBarHeight => 38;
  double get groupFooterHeight => 32;
  double get rowPadding => 16;
  double get keyWidth => 70;
  double get typeWidth => 50;
  double get ageWidth => 20;
  double get pillMaxWidth => 150;
  double get projectMaxWidth => 110;
  double get noteMaxWidth => 150;
  double get typeBreakpoint => 520;
  double get projectBreakpoint => 700;

  /// Groups longer than this end with "Show N more".
  int get groupLimit => 25;

  double rowHeight(RowDensity density) => switch (density) {
        RowDensity.compact => 36,
        RowDensity.comfortable => 44,
      };

  // Corners
  BorderRadius get sidebarRadius => const BorderRadius.all(Radius.circular(18));
  BorderRadius get groupRadius => const BorderRadius.all(Radius.circular(16));
  BorderRadius get groupBarRadius =>
      const BorderRadius.all(Radius.circular(12));
  BorderRadius get lastRowRadius =>
      const BorderRadius.vertical(bottom: Radius.circular(16));
  BorderRadius get navRadius => const BorderRadius.all(Radius.circular(9));
  BorderRadius get filterRadius => const BorderRadius.all(Radius.circular(6));
  BorderRadius get checkboxRadius =>
      const BorderRadius.all(Radius.circular(3.5));
  BorderRadius get markRadius => const BorderRadius.all(Radius.circular(2));
  BorderRadius get roundRadius => const BorderRadius.all(Radius.circular(100));

  // Shadows
  List<BoxShadow> get sidebarShadows => const [
        BoxShadow(
            color: Color(0x1A000000), blurRadius: 32, offset: Offset(0, 10)),
        BoxShadow(color: Color(0x0D000000), spreadRadius: 1),
      ];
  BoxShadow get segmentShadow => const BoxShadow(
      color: Color(0x29000000), blurRadius: 3, offset: Offset(0, 1));
  BoxShadow get pillShadow => const BoxShadow(
      color: Color(0x1F000000), blurRadius: 2, offset: Offset(0, 1));

  // Text styles. Each sets its spacing and line height: Material's defaults
  // are wide, and make the text look a size larger than it is.
  TextStyle _text(double size, FontWeight weight, Color color,
          {double spacing = 0, double height = 1.3, bool figures = false}) =>
      TextStyle(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: spacing,
          height: height,
          fontFeatures: figures ? const [FontFeature.tabularFigures()] : null,
          color: color);

  TextStyle get pageTitle =>
      _text(30, FontWeight.w700, textPrimary, spacing: -0.6, height: 1.2);
  TextStyle get cardTitle => _text(14, FontWeight.w600, textPrimary);
  TextStyle get groupTitle => _text(13, FontWeight.w600, textPrimary);
  TextStyle get body => _text(13, FontWeight.w400, textPrimary);
  TextStyle get bodySecondary => _text(13, FontWeight.w400, textSecondary);
  TextStyle get filter => _text(12.5, FontWeight.w400, textPrimary);
  TextStyle get button => _text(12.5, FontWeight.w500, textPrimary);
  TextStyle get small => _text(12, FontWeight.w400, textPrimary);
  TextStyle get muted => _text(12, FontWeight.w400, textSecondary);
  TextStyle get count =>
      _text(12, FontWeight.w400, textSecondary, figures: true);
  TextStyle get link => _text(12, FontWeight.w400, accent, figures: true);
  TextStyle get sectionLabel => _text(11, FontWeight.w600, textSecondary);

  TextStyle rowTitle(RowDensity density) => _text(
      density == RowDensity.compact ? 12.5 : 13, FontWeight.w500, textPrimary);

  TextStyle avatarText(double size) => _text(
      size >= userAvatar
          ? 12
          : size >= rowAvatar
              ? 8.5
              : 8,
      FontWeight.w500,
      onAvatar,
      height: 1);

  static DeskTheme of(BuildContext context) =>
      Theme.of(context).extension<DeskTheme>()!;

  /// macOS draws its window buttons over the page; Windows has a title bar.
  static bool get hasFloatingWindowButtons =>
      defaultTargetPlatform == TargetPlatform.macOS;

  /// For the segmented thumb; none when the system asks for reduced motion.
  static Duration motion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 100);

  static const _toDo = Color(0xFF6B7380);
  static const _clarify = Color(0xFFA855F7);
  static const _inProgress = Color(0xFF3B82F6);
  static const _inReview = Color(0xFF6366F1);
  static const _amber = Color(0xFFD98A1F);
  static const _green = Color(0xFF22A55B);
  static const _red = Color(0xFFD9363E);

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

  static const _purple = Color(0xFF8B5CF6);

  /// The square before a ticket's type.
  Color typeColor(String type) => _dot(switch (type.toLowerCase()) {
        'story' => _green,
        'bug' => _red,
        'epic' => _purple,
        'task' || 'sub-task' || 'subtask' => _inProgress,
        _ => _toDo,
      });

  static const light = DeskTheme(
    textPrimary: Color(0xFF1D1D1F),
    textSecondary: Color(0xFF5C5C61),
    accent: Color(0xFF0A66D8),
    accentHover: Color(0xFF0857BA),
    onAccent: Color(0xFFFFFFFF),
    pageBase: Color(0xFFFFFFFF),
    groupFill: Color(0xFFF5F5F7),
    divider: Color(0x0F000000),
    rowHover: Color(0x08000000),
    sidebarTop: Color(0xE0FBF7F8),
    sidebarBottom: Color(0xE0F6F6F8),
    sidebarBorder: Color(0xE6FFFFFF),
    controlFill: Color(0x12000000),
    segmentThumb: Color(0xFFFFFFFF),
    pillFill: Color(0xFFFFFFFF),
    toolbarIcon: Color(0xFF3A3A3F),
    keyFill: Color(0x1A0A66D8),
    claudeText: Color(0xFFA8481F),
    claudeFill: Color(0x2ED97757),
    claudeHover: Color(0x4DD97757),
    avatar: Color(0xFF5B45D6),
    onAvatar: Color(0xFFFFFFFF),
    checkBorder: Color(0xFF8A8A90),
    switchOn: Color(0xFF1F8A4C),
    switchTrack: Color(0xFFA9A9B4),
    danger: Color(0xFFB81F2D),
    dangerFill: Color(0xFFFDE8EA),
    warning: Color(0xFF7A4A00),
    warningFill: Color(0xFFFFF3DA),
    success: Color(0xFF14713A),
    review: Color(0xFF5B45D6),
    dotLift: 0,
  );

  static const dark = DeskTheme(
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFA8A8AE),
    accent: Color(0xFF7DB2FF),
    accentHover: Color(0xFFA0C7FF),
    onAccent: Color(0xFF06142E),
    pageBase: Color(0xFF1C1C1E),
    groupFill: Color(0xFF2C2C2E),
    divider: Color(0x14FFFFFF),
    rowHover: Color(0x0DFFFFFF),
    sidebarTop: Color(0xCC2C2C2E),
    sidebarBottom: Color(0xCC2C2C2E),
    sidebarBorder: Color(0x1FFFFFFF),
    controlFill: Color(0x1AFFFFFF),
    segmentThumb: Color(0xFF636366),
    pillFill: Color(0xFF3A3A3C),
    toolbarIcon: Color(0xFFE5E5EA),
    keyFill: Color(0x297DB2FF),
    claudeText: Color(0xFFFFB892),
    claudeFill: Color(0x33D97757),
    claudeHover: Color(0x4DD97757),
    avatar: Color(0xFF5B45D6),
    onAvatar: Color(0xFFFFFFFF),
    checkBorder: Color(0xFF8E8E93),
    switchOn: Color(0xFF2E9E5B),
    switchTrack: Color(0xFF5E5E63),
    danger: Color(0xFFFFA3A8),
    dangerFill: Color(0xFF4A2529),
    warning: Color(0xFFFFD08A),
    warningFill: Color(0xFF44361C),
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
