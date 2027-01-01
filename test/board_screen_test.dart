import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:triage/main.dart';
import 'package:triage/models/settings.dart';
import 'package:triage/models/ticket.dart';
import 'package:triage/services/jira_service.dart';
import 'package:triage/state/app_state.dart';
import 'package:triage/theme/app_theme.dart';
import 'package:triage/widgets/person_field.dart';
import 'package:triage/widgets/desk_sidebar.dart';
import 'package:triage/widgets/ticket_group.dart';
import 'package:triage/widgets/ticket_row.dart';
import 'package:triage/widgets/ui/ui.dart';

import 'support/demo_state.dart';

void main() {
  Future<AppState> show(WidgetTester tester, Size size,
      {bool github = true, int tickets = 9}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    final app = (await tester
        .runAsync(() => demoState(github: github, tickets: tickets)))!;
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

  testWidgets('the sidebar is beside the list, or opens when narrow',
      (tester) async {
    await show(tester, const Size(1200, 900));
    expect(tester.getTopRight(find.byType(DeskSidebar)).dx,
        lessThan(tester.getTopLeft(find.byType(TicketRow).first).dx));

    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpAndSettle();
    expect(find.byType(DeskSidebar), findsNothing);
    await tester.tap(find.byTooltip('Show sidebar'));
    await tester.pumpAndSettle();
    expect(find.byType(DeskSidebar), findsOneWidget);
    await tester.tap(find.text('Needs you'));
    await tester.pumpAndSettle();
    expect(find.byType(DeskSidebar), findsNothing);
  });

  testWidgets('at least 15 tickets fit a 1280 by 820 window', (tester) async {
    await show(tester, const Size(1280, 820), tickets: 40);
    final whole = find.byType(TicketRow).evaluate().where((e) {
      final box = e.renderObject! as RenderBox;
      return box.localToGlobal(Offset(0, box.size.height)).dy <= 820;
    });
    expect(whole.length, greaterThanOrEqualTo(15));
    for (final e in whole) {
      expect(e.size!.height, 36);
    }
  });

  testWidgets('a long group is shortened, and can be closed', (tester) async {
    final app = await show(tester, const Size(1200, 3000), tickets: 40);
    final total = app.groupedByStatus['To Do']!.length;
    expect(total, greaterThan(25));
    await tester.tap(find.text('Show ${total - 25} more'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketRow), findsNWidgets(40));

    final group = find.byKey(const ValueKey('status:To Do'));
    await tester
        .tap(find.descendant(of: group, matching: find.text('To Do')).first);
    await tester.pumpAndSettle();
    expect(app.settings.collapsedGroups, {'status:To Do'});
    expect(find.byType(TicketRow), findsNWidgets(40 - total));
    expect(find.byType(TicketGroup<Ticket>), findsNWidgets(2));
  });

  testWidgets('search narrows the list, also inside closed groups',
      (tester) async {
    final app = await show(tester, const Size(1200, 900));
    app.toggleGroup('status:To Do');
    await tester.enterText(find.byType(TextField), 'shop-104');
    await tester.pumpAndSettle();
    expect(find.byType(TicketRow), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(app.search, isEmpty);
  });

  testWidgets('a ticket sent to me names the sender and can be finished',
      (tester) async {
    final app = await show(tester, const Size(1200, 900));
    await tester.runAsync(() => app.addAttention('SHOP-900', 'Sara'));
    await tester.pumpAndSettle();
    expect(find.textContaining('From Sara'), findsOneWidget);
    // Still no overflow where there is the least room.
    tester.view.physicalSize = const Size(480, 900);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(RegExp('^Done')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('SHOP-900'), findsNothing);
  });

  testWidgets('several pull requests can be given to Claude at once',
      (tester) async {
    final app = await show(tester, const Size(1200, 900));
    app.setView(MainView.pullRequests);
    await tester.pumpAndSettle();
    expect(find.textContaining('selected'), findsNothing);

    Finder checkbox(int number) => find.descendant(
        of: find.byKey(ValueKey('o/shop#$number')),
        matching: find.byType(DeskCheckbox));
    await tester.tap(checkbox(41));
    await tester.pumpAndSettle();
    expect(find.text('1 pull request selected'), findsOneWidget);
    // At the end of the header, in line with the rows' last button.
    expect(tester.getTopRight(find.text('Select none')).dx,
        greaterThan(1200 - 28 - 16 - 2));
    await tester.tap(find.text('Select all').first);
    await tester.tap(checkbox(43));
    await tester.pumpAndSettle();
    expect(find.text('3 pull requests selected'), findsOneWidget);
    await tester.tap(checkbox(43));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ask Claude'));
    await tester.pumpAndSettle();
    expect(find.text('Ask Claude about 2 pull requests'), findsOneWidget);
    expect(find.text('o/shop: #41, #42'), findsOneWidget);
    expect(find.textContaining('Review each of the pull requests'),
        findsOneWidget);

    // A project that can't be opened keeps the dialog and the selection.
    await tester.enterText(find.byType(TextField).last, 'shop');
    await tester.tap(find.text('Open Claude'));
    await tester.pumpAndSettle();
    expect(find.textContaining('owner/name, or'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('2 pull requests selected'), findsOneWidget);
  });

  testWidgets('the row size is a setting', (tester) async {
    final app = await show(tester, const Size(1200, 900));
    app.setDensity(RowDensity.comfortable);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TicketRow).first).height, 44);
    expect(AppSettings.fromRawJson(app.settings.toRawJson()).density,
        RowDensity.comfortable);
  });

  testWidgets('the project shows only when there are several', (tester) async {
    final app = await show(tester, const Size(1200, 900));
    final project = find.descendant(
        of: find.byType(TicketRow), matching: find.text('Shop'));
    expect(project, findsWidgets);
    app.toggleProjectHidden('BACK');
    await tester.pumpAndSettle();
    expect(find.byType(TicketRow), findsWidgets);
    expect(project, findsNothing);
  });

  testWidgets('a click on a filter label switches it', (tester) async {
    final app = await show(tester, const Size(1200, 1000));
    final filters = find.byType(DeskSidebar);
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
    final handles = find.byType(TicketRow);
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

  testWidgets('controls are at least 24 high and icon buttons are named',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const Size(1200, 1000));
    for (final type in [DeskButton, DeskIconButton, KeyChip]) {
      for (final e in find.byType(type).evaluate()) {
        expect(e.size!.height, greaterThanOrEqualTo(24), reason: '$type');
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
        const Color(0xFFD98A1F));
    expect(DeskTheme.light.statusColor('Shipped', 'done'),
        const Color(0xFF22A55B));
  });
}
