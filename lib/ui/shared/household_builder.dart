import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/household.dart';

/// Builds from the current household and day, and stands in while the
/// database opens or when it cannot be read.
class const HouseholdBuilder({
  super.key,
  required final Widget Function(
    BuildContext context,
    Household household,
    CalendarDay today,
  )
  builder,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CalendarDay today = ref.watch(todayProvider);
    final AsyncValue<Household> household = ref.watch(householdProvider);
    return household.when(
      skipLoadingOnReload: true,
      data: (household) => builder(context, household, today),
      loading: () => const ELoadingState(),
      error: (error, _) => EEmptyState(
        title: 'Could not read your home',
        message: '$error',
        icon: Icons.error_outline,
      ),
    );
  }
}
