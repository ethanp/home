import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/home_search.dart';
import '../../model/household.dart';
import '../../model/timeline_event.dart';
import '../shared/event_row.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';
import '../shared/household_builder.dart';
import '../shared/note_row.dart';
import '../shared/todo_row.dart';

/// Finds anything by its words, grouped by kind.
class const SearchPage() extends StatefulWidget {
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState() extends State<SearchPage> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EScaffoldShell(
    appBar: EAppHeader(
      title: 'Search',
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: 'Close',
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
    body: HouseholdBuilder(
      builder: (context, household, today) => EPageList(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          ETextField(
            controller: _query,
            autofocus: true,
            autocorrect: false,
            hintText: 'Things, todos, log, businesses, notes',
            onChanged: (_) => setState(() {}),
          ),
          ELayout.vSpace.lg,
          ..._results(HomeSearch(household, _query.text), household, today),
        ],
      ),
    ),
  );

  List<Widget> _results(
    HomeSearch found,
    Household household,
    CalendarDay today,
  ) {
    if (found.isBlank) return const [];
    if (found.foundNothing) return const [SectionHint('Nothing found.')];
    return [
      _group('Things', [
        for (final thing in found.things)
          _placeRow(
            thing.name,
            household.summaryOf(thing, today),
            ThingPlace(thing.id),
          ),
      ]),
      _group('Todos', [
        for (final todo in found.todos)
          TodoRow(todo: todo, household: household, today: today),
      ]),
      _group('Estimates', [
        for (final estimate in found.estimates)
          _placeRow(
            estimate.title,
            household.thingById(estimate.thingId)?.name ?? '',
            ThingPlace(estimate.thingId),
          ),
      ]),
      _group('Log', [
        for (final entry in found.logEntries)
          EventRow(event: LoggedEvent(entry), household: household),
      ]),
      _group('Businesses', [
        for (final business in found.businesses)
          _placeRow(business.name, business.area, BusinessPlace(business.id)),
      ]),
      _group('Notes', [for (final note in found.notes) NoteRow(note: note)]),
    ];
  }

  Widget _group(String title, List<Widget> rows) => rows.isEmpty
      ? const SizedBox.shrink()
      : HomeSection(title: title, children: rows);

  Widget _placeRow(String title, String detail, HomePlace place) => InkWell(
    onTap: () => _leaveFor(place),
    borderRadius: ELayout.borderRadiusSm,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: EText.label.medium),
          Text(detail, style: EText.label.small.muted),
        ],
      ),
    ),
  );

  /// Beside panes the search closes over the place it found; on a phone the
  /// place opens on top, and going back returns to the results.
  void _leaveFor(HomePlace place) {
    HomeNavigation.show(context, place);
    if (HomeNavigation.isBesidePanes(context)) Navigator.of(context).pop();
  }
}
