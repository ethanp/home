import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/business.dart';
import '../../model/household.dart';
import '../../model/thing.dart';
import '../../model/timeline_event.dart';
import '../../model/todo.dart';
import '../forms/business_form.dart';
import '../forms/fact_form.dart';
import '../forms/log_entry_form.dart';
import '../forms/note_form.dart';
import '../forms/todo_form.dart';
import '../shared/event_row.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';
import '../shared/note_row.dart';
import '../shared/thing_condition_tone.dart';
import '../shared/todo_row.dart';
import 'estimates_section.dart';
import 'repeating_section.dart';

/// A thing's sections, one card each. The page or pane around it scrolls.
class const ThingDetail({
  super.key,
  required final Thing thing,
  required final Household household,
  required final CalendarDay today,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _status(),
      EstimatesSection(thing: thing, household: household),
      if (household.repeatingTodosOf(thing.id).isNotEmpty)
        RepeatingSection(thing: thing, household: household, today: today),
      _todos(context),
      _facts(context),
      _businesses(context),
      _notes(context),
      _log(context),
    ],
  );

  Widget _status() => Padding(
    padding: const EdgeInsets.only(bottom: ELayout.spaceMd),
    child: Wrap(
      spacing: ELayout.spaceSm,
      runSpacing: ELayout.spaceSm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        EStatusChip(
          label: thing.condition.nameAsCapitalizedWords,
          tone: thing.condition.tone,
        ),
        if (thing.isBacklogged)
          const EStatusChip(label: 'Backlog', tone: EStatusTone.muted),
        if (thing.statusLine != null)
          Text(thing.statusLine!, style: EText.body.small),
      ],
    ),
  );

  /// Todos that do not repeat; the repeating ones have their rings.
  Widget _todos(BuildContext context) {
    final List<Todo> once = [
      ...household.datedTodosOf(thing.id).where((todo) => todo.repeat == null),
      ...household.backlogTodosOf(thing.id),
    ];
    return HomeSection(
      title: 'Todos',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        TodoForm(thingId: thing.id),
      ),
      children: [
        if (once.isEmpty) const SectionHint('Nothing else to do.'),
        for (final todo in once)
          TodoRow(
            todo: todo,
            household: household,
            today: today,
            showsThing: false,
          ),
      ],
    );
  }

  Widget _facts(BuildContext context) {
    final List<ThingFact> facts = household.factsOf(thing.id);
    return HomeSection(
      title: 'Facts',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        FactForm(thingId: thing.id),
      ),
      children: [
        if (facts.isEmpty)
          const SectionHint('Model numbers, sizes, account numbers.'),
        for (final fact in facts)
          InkWell(
            onTap: () => HomeNavigation.openForm<void>(
              context,
              FactForm(thingId: thing.id, fact: fact),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ELayout.spaceXs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(fact.label, style: EText.body.small.muted),
                  ),
                  ELayout.hSpace.sm,
                  Expanded(
                    flex: 3,
                    child: Text(fact.value, style: EText.body.small.primary),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _businesses(BuildContext context) {
    final List<Business> businesses = household.businessesOf(thing.id);
    return HomeSection(
      title: 'Businesses',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<Business>(
        context,
        BusinessForm(thingId: thing.id),
      ),
      children: [
        if (businesses.isEmpty) const SectionHint('Nobody works on this yet.'),
        for (final business in businesses)
          InkWell(
            onTap: () =>
                HomeNavigation.show(context, BusinessPlace(business.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(business.name, style: EText.label.medium),
                  ),
                  Text(business.area, style: EText.label.small.muted),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _notes(BuildContext context) {
    final notes = household.notesOf(thingId: thing.id);
    return HomeSection(
      title: 'Notes',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        NoteForm(thingId: thing.id),
      ),
      children: [
        if (notes.isEmpty) const SectionHint('No notes yet.'),
        for (final note in notes) NoteRow(note: note),
      ],
    );
  }

  Widget _log(BuildContext context) {
    final List<TimelineEvent> events = household.pastEventsOf(
      thingId: thing.id,
    );
    return HomeSection(
      title: 'Log',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        LogEntryForm(thingId: thing.id),
      ),
      children: [
        if (events.isEmpty) const SectionHint('Nothing logged yet.'),
        for (final event in events)
          EventRow(event: event, household: household, showsThing: false),
      ],
    );
  }
}
