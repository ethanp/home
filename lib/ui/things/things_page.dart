import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_identity.dart';
import '../../model/household.dart';
import '../forms/thing_form.dart';
import '../search/search_page.dart';
import '../shared/compose_bar.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';
import '../shared/household_builder.dart';
import '../shared/todo_row.dart';
import 'thing_tile.dart';

/// The first tab: what is due next, what needs a decision, and what is fine.
class const ThingsPage() extends StatelessWidget {
  static const _nextUpCount = 3;

  @override
  Widget build(BuildContext context) => EScaffoldShell(
    appBar: EAppHeader(
      title: AppIdentity.displayName,
      actions: [
        const ESyncPhaseIcon(),
        IconButton(
          tooltip: 'Search',
          icon: const Icon(Icons.search),
          onPressed: () =>
              HomeNavigation.openForm<void>(context, const SearchPage()),
        ),
        IconButton(
          tooltip: 'New thing',
          icon: const Icon(Icons.add),
          onPressed: () => ThingForm.addAndShow(context),
        ),
      ],
    ),
    body: HouseholdBuilder(
      builder: (context, household, today) => household.isEmpty
          ? _firstThing(context)
          : PageOverComposeBar(page: _sections(context, household, today)),
    ),
  );

  Widget _firstThing(BuildContext context) => EEmptyState(
    title: 'Nothing here yet',
    message:
        'Add a thing you look after, such as your car or the air filters. '
        'Its todos, log, estimates and notes stay with it.',
    icon: Icons.home_outlined,
    action: FilledButton(
      onPressed: () => ThingForm.addAndShow(context),
      child: const Text('Add a thing'),
    ),
  );

  Widget _sections(
    BuildContext context,
    Household household,
    CalendarDay today,
  ) => EPageList(
    children: [
      _nextUp(context, household, today),
      if (household.thingsNeedingDecision.isNotEmpty) ...[
        const _GroupTitle('Needs a decision'),
        ThingTileGrid(
          things: household.thingsNeedingDecision,
          household: household,
          today: today,
        ),
      ],
      if (household.thingsInGoodShape.isNotEmpty) ...[
        const _GroupTitle('In good shape'),
        ThingTileGrid(
          things: household.thingsInGoodShape,
          household: household,
          today: today,
        ),
      ],
    ],
  );

  Widget _nextUp(
    BuildContext context,
    Household household,
    CalendarDay today,
  ) => HomeSection(
    title: 'Next up',
    actionLabel: 'All dates',
    onAction: () => HomeNavigation.show(context, const TimelinePlace()),
    children: [
      if (household.datedTodos.isEmpty)
        const SectionHint('Nothing has a date yet.'),
      for (final todo in household.datedTodos.take(_nextUpCount))
        TodoRow(todo: todo, household: household, today: today),
    ],
  );
}

class const _GroupTitle(final String title) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, ELayout.spaceSm, 4, ELayout.spaceSm),
    child: Text(title, style: EText.sectionTitle),
  );
}
