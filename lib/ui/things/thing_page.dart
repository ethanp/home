import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/thing.dart';
import '../forms/thing_form.dart';
import '../shared/compose_bar.dart';
import '../shared/home_place.dart';
import '../shared/household_builder.dart';
import 'thing_detail.dart';

/// Everything about one thing, as a page of its own.
class const ThingPage({super.key, required final String thingId})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => HouseholdBuilder(
    builder: (context, household, today) {
      final Thing? thing = household.thingById(thingId);
      return EScaffoldShell(
        appBar: EAppHeader(
          title: thing?.name ?? 'Removed',
          actions: [
            if (thing != null)
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => HomeNavigation.openForm<void>(
                  context,
                  ThingForm(thing: thing),
                ),
              ),
          ],
        ),
        body: thing == null
            ? const EEmptyState(
                title: 'This thing was removed',
                message: 'Its log is still in the timeline.',
              )
            : PageOverComposeBar(
                composeBar: ComposeBar(
                  hint: 'Add to ${thing.name.toLowerCase()}',
                  thingId: thing.id,
                ),
                page: EPageScrollView(
                  child: ThingDetail(
                    thing: thing,
                    household: household,
                    today: today,
                  ),
                ),
              ),
      );
    },
  );
}
