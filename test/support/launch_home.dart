import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_ui/testing.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/data/home_providers.dart';
import 'package:home/model/home_record.dart';
import 'package:home/ui/home_shell.dart';

import 'in_memory_home_dao.dart';
import 'sample_household.dart';

extension LaunchHome on WidgetTester {
  /// Starts the app on [screen] over [records], the sample home unless given.
  Future<InMemoryHomeDao> launchHome(
    EScreenFixture screen, {
    List<HomeRecord>? records,
  }) async {
    screen.apply(this);
    final CalendarDay today = CalendarDay.today();
    final dao = InMemoryHomeDao(records ?? SampleHousehold(today).records);
    await pumpWidget(
      ProviderScope(
        overrides: [
          homeDaoProvider.overrideWith((ref) async => dao),
          todayProvider.overrideWithValue(today),
          syncStatusDetailsProvider.overrideWithValue(
            SyncStatusDetails(
              phase: SyncPhase.synced,
              caption: 'Synced',
              connected: true,
            ),
          ),
        ],
        child: const EApp(displayName: 'Home', home: HomeShell()),
      ),
    );
    await pumpAndSettle();
    return dao;
  }
}

final macWindow = EScreenFixture.macWindow(width: 1440, height: 900);
