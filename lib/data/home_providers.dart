import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/household.dart';
import 'home_dao.dart';

final homeDaoProvider = FutureProvider<HomeDao>(
  (ref) async => HomeDao(await ref.watch(powerSyncDatabaseProvider.future)),
);

final householdProvider = StreamProvider<Household>((ref) async* {
  final HomeDao dao = await ref.watch(homeDaoProvider.future);
  yield* dao.watchHousehold();
});

/// The current day, which moves on at midnight while the app stays open.
/// Everything that counts days reads this, so a test can pin it.
final todayProvider = Provider<CalendarDay>((ref) {
  final CalendarDay today = CalendarDay.today();
  final untilMidnight = Timer(
    today.plusDays(1).localMidnight.difference(clock.now()) +
        const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(untilMidnight.cancel);
  return today;
});
