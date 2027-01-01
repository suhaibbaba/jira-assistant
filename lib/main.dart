import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:triage/config/app_info.dart';
import 'package:triage/l10n/gen/app_localizations.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/screens/connect_screen.dart';
import 'package:triage/screens/board_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = AppState();
  await appState.bootstrap();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const TriageApp(),
    ),
  );
}

class TriageApp extends StatefulWidget {
  const TriageApp({super.key});

  @override
  State<TriageApp> createState() => _TriageAppState();
}

class _TriageAppState extends State<TriageApp> with WidgetsBindingObserver {
  late final AppState _app = context.read<AppState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _app.addListener(_applyTheme);
    AppColors.apply(_wanted);
  }

  @override
  void dispose() {
    _app.removeListener(_applyTheme);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Brightness get _wanted => switch (_app.settings.themeMode) {
        'light' => Brightness.light,
        'dark' => Brightness.dark,
        _ => WidgetsBinding.instance.platformDispatcher.platformBrightness,
      };

  @override
  void didChangePlatformBrightness() => _applyTheme();

  /// AppColors is read directly, not through an inherited widget, so every
  /// widget is told to rebuild. Their state (typed text, scroll) is kept.
  void _applyTheme() {
    if (!mounted || AppColors.brightness == _wanted) return;
    AppColors.apply(_wanted);
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    setState(() {});
    context.visitChildElements(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.appNameFull,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      themeAnimationDuration: Duration.zero,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // On macOS the page reaches under the window buttons. The other screens
      // keep clear of them as they would of a phone's status bar.
      builder: (context, child) => DeskTheme.hasFloatingWindowButtons
          ? MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  padding: EdgeInsets.only(
                      top: DeskTheme.of(context).windowButtonsHeight)),
              child: child!)
          : child!,
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.isConfigured) {
      return const BoardScreen();
    }
    return const ConnectScreen();
  }
}
