import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:triage/main.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/services/jira_service.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/person_field.dart';
import 'package:triage/widgets/sidebar.dart';
import 'package:triage/widgets/ui/ui.dart';

import 'support/demo_state.dart';

void main() {
  Future<AppState> show(WidgetTester tester, Size size,
      {bool github = true}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    final app = (await tester.runAsync(() => demoState(github: github)))!;
    await tester.pumpWidget(
        ChangeNotifierProvider.value(value: app, child: const TriageApp()));
    await tester.pumpAndSettle();
    addTearDown(() => tester.runAsync(app.signOut));
    return app;
  }

  // An overflow on any of these is a test failure by itself.
  for (final width in [1600.0, 1100.0, 800.0, 480.0]) {
    testWidgets('both tabs fit a window $width wide', (tester) async {
      final app = await show(tester, Size(width, 900));
      for (final mode in ['light', 'dark']) {
        app.setThemeMode(mode);
        for (final view in MainView.values) {
          app.setView(view);
          await tester.pumpAndSettle();
        }
      }
      app
        ..setView(MainView.tickets)
        ..setScope(ViewScope.team);
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('the filters are beside the list, or above it when narrow',
      (tester) async {
    await show(tester, const Size(1200, 900));
    final heading = find.descendant(
        of: find.byType(SectionHeader), matching: find.text('To Do'));
    expect(tester.getTopRight(find.byType(Sidebar)).dx,
        lessThan(tester.getTopLeft(heading).dx));

    tester.view.physicalSize = const Size(800, 1400);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(Sidebar)).dy,
        lessThan(tester.getTopLeft(heading).dy));
  });

  testWidgets('a click on a filter label switches it', (tester) async {
    final app = await show(tester, const Size(1200, 1000));
    final filters = find.byType(Sidebar);
    await tester
        .tap(find.descendant(of: filters, matching: find.text('To Do')));
    await tester.pumpAndSettle();
    expect(app.settings.isStatusVisible('To Do', 'new'), isFalse);

    await tester.tap(find.descendant(of: filters, matching: find.text('Shop')));
    await tester.pumpAndSettle();
    expect(app.settings.hiddenProjectKeys, {'SHOP'});
  });

  testWidgets('tickets can still be dragged into another order',
      (tester) async {
    final app = await show(tester, const Size(1200, 1000));
    final before = [for (final t in app.groupedByStatus['To Do']!) t.key];
    final handles = find.byTooltip('Drag to reorder');
    final step =
        tester.getCenter(handles.at(1)) - tester.getCenter(handles.at(0));
    final drag = await tester.startGesture(tester.getCenter(handles.at(0)));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 4; i++) {
      await drag.moveBy(step / 5);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    final after = [for (final t in app.groupedByStatus['To Do']!) t.key];
    expect(after, [before[1], before[0], ...before.skip(2)]);
  });

  testWidgets('controls are at least 28 high and icon buttons are named',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const Size(1200, 1000));
    for (final type in [DeskButton, DeskIconButton, KeyChip]) {
      for (final e in find.byType(type).evaluate()) {
        expect(e.size!.height, greaterThanOrEqualTo(28), reason: '$type');
      }
    }
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('a ticket can only be added once both fields are filled',
      (tester) async {
    await show(tester, const Size(1200, 1000));
    await tester.tap(find.text('New ticket'));
    await tester.pumpAndSettle();
    final fields = find.byType(AppTextField);
    Future<void> type(int i, String text) async {
      await tester.enterText(fields.at(i), text);
      await tester.pumpAndSettle();
    }

    // A disabled button ignores the tap, so the dialog stays open.
    Future<bool> addCloses() async {
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      return fields.evaluate().isEmpty;
    }

    expect(find.text('Enter the ticket key.'), findsNothing);
    expect(await addCloses(), isFalse);

    await type(0, 'SHOP-1');
    expect(await addCloses(), isFalse);
    await type(1, '   ');
    expect(find.text('Enter who sent it.'), findsOneWidget);
    expect(await addCloses(), isFalse);

    await type(1, 'Sam');
    await type(0, '');
    expect(find.text('Enter the ticket key.'), findsOneWidget);
    expect(await addCloses(), isFalse);

    await type(0, 'SHOP-1');
    expect(find.text('Enter the ticket key.'), findsNothing);
    expect(await addCloses(), isTrue);
  });

  testWidgets('@ lists the people in Jira to pick from', (tester) async {
    await show(tester, const Size(1200, 1000));
    await tester.tap(find.text('New ticket'));
    await tester.pumpAndSettle();
    final sender = find.byType(AppTextField).at(1);
    Future<void> type(String text) async {
      await tester.enterText(sender, text);
      await tester.pumpAndSettle();
    }

    await type('Sa');
    expect(find.text('Sara Novak'), findsNothing);
    await type('@');
    expect(find.text('Sara Novak'), findsOneWidget);
    expect(find.text('Omar Haddad'), findsOneWidget);
    expect(find.text('Samir Old'), findsNothing);
    expect(find.text('Enter who sent it.'), findsNothing);
    expect(find.text('Sales Bot'), findsNothing);

    await type('@nov');
    expect(find.text('Omar Haddad'), findsNothing);
    await tester.tap(find.text('Sara Novak'));
    await tester.pumpAndSettle();
    final field = tester.widget<AppTextField>(sender);
    expect(field.controller!.text, 'Sara Novak');

    // Enter picks the highlighted person and leaves the dialog open.
    await type('@om');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(field.controller!.text, 'Omar Haddad');
    expect(sender, findsOneWidget);
  });

  testWidgets('@ in Settings adds a teammate from Jira', (tester) async {
    final app = await show(tester, const Size(1200, 1600));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final field = find.descendant(
        of: find.byType(PersonField), matching: find.byType(AppTextField));
    await tester.enterText(field, '@nov');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sara Novak'));
    await tester.pumpAndSettle();
    expect(app.settings.team.last.accountId, 'Sara Novak');
    expect(tester.widget<AppTextField>(field).controller!.text, isEmpty);

    // Someone already in the team is not offered again.
    await tester.enterText(field, '@');
    await tester.pumpAndSettle();
    expect(find.text('Omar Haddad'), findsOneWidget);
    expect(find.text('Sara Novak'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  test('teammates are found by account id, older ones by email', () {
    final team = [
      TeamMember(name: 'Sara', accountId: 'a1'),
      TeamMember.fromJson({'name': 'Sam', 'email': 'sam@x.test'}),
    ];
    expect(JiraService.teamJql(team), contains('in ("a1", "sam@x.test")'));
    expect(TeamMember.fromJson(team.first.toJson()).accountId, 'a1');
  });

  test('switching a teammate off hides their tickets', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final app = await demoState();
    app.settings.team = [TeamMember(name: 'Sam Lee', accountId: 'me')];
    app.setScope(ViewScope.team);
    int shown() =>
        app.groupedByStatus.values.fold(0, (sum, list) => sum + list.length);
    final before = shown();
    app.toggleTeamMemberVisible(app.settings.team.single);
    expect(shown(), lessThan(before));
    await app.signOut();
  });

  test('without access to the user list, people come from the tickets',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final app = await demoState(users: false);
    expect((await app.loadPeople()).map((p) => (p.name, p.accountId)),
        [('Sam Lee', 'me')]);
    await app.signOut();
  });

  testWidgets('one button switches between light and dark', (tester) async {
    final app = await show(tester, const Size(1200, 1000));
    app.setThemeMode('light');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Use dark mode'));
    await tester.pumpAndSettle();
    expect(app.settings.themeMode, 'dark');
    await tester.tap(find.byTooltip('Use light mode'));
    await tester.pumpAndSettle();
    expect(app.settings.themeMode, 'light');
  });

  testWidgets('reduced motion switches the segments at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, const Size(1200, 1000));
    final thumb =
        tester.widget<AnimatedAlign>(find.byType(AnimatedAlign).first);
    expect(thumb.duration, Duration.zero);
  });

  test('status colors follow the name, then the category', () {
    expect(DeskTheme.light.statusColor('Won’t Do', 'done'),
        const Color(0xFFF59E0B));
    expect(DeskTheme.light.statusColor('Shipped', 'done'),
        const Color(0xFF22C55E));
  });
}
