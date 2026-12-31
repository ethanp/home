import 'package:ethan_ui/testing.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/model/todo.dart';
import 'package:home/ui/things/thing_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/launch_home.dart';

void main() {
  const EScreenFixture phone = EScreenFixture.ethansIphone;

  testWidgets('marking a filter changed logs it and moves it on', (
    tester,
  ) async {
    final dao = await tester.launchHome(phone);
    await tester.tap(find.byTooltip('Mark done').first);
    await tester.pumpAndSettle();
    expect(find.text('Mark done'), findsOneWidget);
    await tester.tap(find.text('Save to log'));
    await tester.pumpAndSettle();
    final Todo todo = dao.household.todos.firstWhere(
      (todo) => todo.id == 'air-filters',
    );
    expect(dao.household.completionsOf(todo), hasLength(4));
    expect(todo.dueOn, todo.repeat!.after(CalendarDay.today()));
  });

  testWidgets('a typed line shows its reading, then saves it', (tester) async {
    final dao = await tester.launchHome(phone);
    await tester.tap(find.text('What happened?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      r'Tightened the bicycle brakes $12',
    );
    await tester.pumpAndSettle();
    expect(find.text('Bicycle'), findsOneWidget);
    expect(find.text(r'$12.00'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final entry = dao.household.logEntries.last;
    expect(entry.title, 'Tightened the bicycle brakes');
    expect((entry.thingId, entry.costCents), ('bicycle', 1200));
  }, tags: 'smoke');

  testWidgets('picking a fix leaves the backlog and a todo to do it', (
    tester,
  ) async {
    final dao = await tester.launchHome(phone);
    await tester.tap(find.widgetWithText(ThingTile, 'Water heater'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick a fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('New water heater, '));
    await tester.pumpAndSettle();
    final household = dao.household;
    expect(household.thingById('water-heater')!.isBacklogged, isFalse);
    expect(
      household.estimates.where((estimate) => estimate.isChosen).single.id,
      'new-heater',
    );
    expect(
      household.backlogTodosOf('water-heater').single.title,
      'Get it fixed: New water heater',
    );
  });

  testWidgets('a new thing opens on its own page', (tester) async {
    await tester.launchHome(phone, records: const []);
    await tester.tap(find.text('Add a thing'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Gutters');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Coming round'), findsNothing);
    expect(find.text('Nothing else to do.'), findsOneWidget);
  });

  for (final tab in ['Things', 'Timeline', 'Businesses']) {
    testWidgets('the end of $tab clears the tab bar', (tester) async {
      await tester.launchHome(phone);
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      await expectPageEndClearsBottomBar(tester);
    });
  }

  testWidgets('a Mac window shows things, one thing and the timeline', (
    tester,
  ) async {
    await tester.launchHome(macWindow);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('ESTIMATES'), findsOneWidget);
    await tester.tap(find.text('Bicycle').first);
    await tester.pumpAndSettle();
    expect(find.text('ESTIMATES'), findsNothing);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'plumbing');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Example Plumbing').last);
    await tester.pumpAndSettle();
    expect(find.text('WOULD I USE THEM AGAIN?'), findsOneWidget);
    expect(find.text('Search'), findsNothing);
  });
}
