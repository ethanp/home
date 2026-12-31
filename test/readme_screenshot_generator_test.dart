import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/ui/things/thing_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/launch_home.dart';

/// Writes the README screenshots over the invented home in
/// `support/sample_household.dart`, dated at the screenshot moment. They are
/// only ever written, never compared:
///
///     flutter test --update-goldens test/readme_screenshot_generator_test.dart
void main() {
  setUpAll(ETheme.loadAssetsForWidgetTests);

  Future<void> capture(WidgetTester tester, String name) async {
    for (var round = 0; round < 3; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pumpAndSettle();
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/$name.png'),
    );
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  const EScreenFixture phone = EScreenFixture(
    name: 'README phone',
    logicalSize: Size(430, 932),
    pixelRatio: 2,
    platform: TargetPlatform.iOS,
    textScale: 1,
  );

  testWidgetsAtScreenshotMoment('mac', (tester) async {
    await tester.launchHome(macWindow);
    await capture(tester, 'mac');
    await tapAndSettle(tester, find.text('Filters').first);
    await capture(tester, 'mac-filters');
  }, skip: !autoUpdateGoldenFiles);

  testWidgetsAtScreenshotMoment('phone', (tester) async {
    await tester.launchHome(phone);
    await capture(tester, 'things');
    await tapAndSettle(tester, find.widgetWithText(ThingTile, 'Water heater'));
    await capture(tester, 'thing');
    await tapAndSettle(tester, find.text('Timeline').last);
    await capture(tester, 'timeline');
  }, skip: !autoUpdateGoldenFiles);

  testWidgetsAtScreenshotMoment('quick entry', (tester) async {
    await tester.launchHome(phone);
    await tapAndSettle(tester, find.text('What happened?'));
    await tester.enterText(
      find.byType(TextField),
      'Changed the air filters yesterday',
    );
    await tester.pumpAndSettle();
    await capture(tester, 'quick-entry');
  }, skip: !autoUpdateGoldenFiles);
}
