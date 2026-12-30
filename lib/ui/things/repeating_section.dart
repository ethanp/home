import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/thing.dart';
import '../../model/todo.dart';
import '../forms/complete_todo_form.dart';
import '../forms/log_entry_form.dart';
import '../forms/todo_form.dart';
import '../shared/countdown_ring.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';
import 'year_lanes.dart';

/// A thing's repeating jobs: a ring counting down to each, when they were
/// done and come due, and the last dates of each.
class const RepeatingSection({
  super.key,
  required final Thing thing,
  required final Household household,
  required final CalendarDay today,
}) extends StatelessWidget {
  static const _pastDatesShown = 3;
  static const _ringColumnWidth = 104.0;

  List<Todo> get _todos => household.repeatingTodosOf(thing.id);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeSection(
        title: 'Coming round',
        actionLabel: 'Add',
        onAction: () => HomeNavigation.openForm<void>(
          context,
          TodoForm(thingId: thing.id, startsRepeating: true),
        ),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            runSpacing: ELayout.spaceMd,
            children: [for (final todo in _todos) _ring(context, todo)],
          ),
        ],
      ),
      HomeSection(
        title: 'Done and due',
        children: [
          YearLanes(todos: _todos, household: household, today: today),
        ],
      ),
      HomeSection(
        title: 'Dates done',
        actionLabel: 'Add a past date',
        onAction: () => HomeNavigation.openForm<void>(
          context,
          LogEntryForm(thingId: thing.id, finishedTodo: _todos.first),
        ),
        children: [_pastDates()],
      ),
    ],
  );

  Widget _ring(BuildContext context, Todo todo) => SizedBox(
    width: ELayout.typeSize(_ringColumnWidth),
    child: Column(
      children: [
        GestureDetector(
          onTap: () =>
              HomeNavigation.openForm<void>(context, TodoForm(todo: todo)),
          child: Column(
            children: [
              CountdownRing(
                todo: todo,
                today: today,
                diameter: ELayout.typeSize(72),
              ),
              ELayout.vSpace.xs,
              Text(
                todo.shortName,
                style: EText.label.medium,
                textAlign: TextAlign.center,
              ),
              Text(
                'due ${todo.dueOn!.caption}',
                style: EText.label.small.muted,
              ),
            ],
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: EColors.accentGlow,
            textStyle: EText.label.medium,
          ),
          onPressed: () => HomeNavigation.openForm<void>(
            context,
            CompleteTodoForm(todo: todo),
          ),
          child: const Text('Done'),
        ),
      ],
    ),
  );

  Widget _pastDates() => Column(
    children: [
      for (final todo in _todos)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ELayout.spaceXs),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(todo.shortName, style: EText.body.small.muted),
              ),
              for (final caption in _pastCaptions(todo))
                Expanded(
                  flex: 2,
                  child: Text(caption, style: EText.body.small.primary),
                ),
            ],
          ),
        ),
    ],
  );

  /// The latest dates, latest first, padded so the columns line up.
  List<String> _pastCaptions(Todo todo) {
    final List<String> captions = household
        .completionsOf(todo)
        .take(_pastDatesShown)
        .mapL((entry) => entry.happenedOn.caption);
    if (captions.isEmpty) captions.add('None');
    return [
      ...captions,
      ...List.filled(_pastDatesShown - captions.length, ''),
    ];
  }
}
