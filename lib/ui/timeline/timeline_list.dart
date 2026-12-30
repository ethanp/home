import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/timeline_event.dart';
import '../../model/todo.dart';
import '../shared/event_row.dart';
import '../shared/home_section.dart';
import '../shared/todo_row.dart';
import 'timeline_rail.dart';

enum _TimelineScope() {
  all,
  todo,
  done;

  String get label => this == todo ? 'To do' : name.capitalize;
}

/// The home on one line through time: the backlog on top, what is coming
/// with the furthest first, today, then what happened, latest first.
class const TimelineList({
  super.key,
  required final Household household,
  required final CalendarDay today,
}) extends StatefulWidget {
  @override
  State<TimelineList> createState() => _TimelineListState();
}

class _TimelineListState() extends State<TimelineList> {
  _TimelineScope _scope = _TimelineScope.all;
  String? _thingId;

  Household get _household => widget.household;

  bool _isShown(String? thingId) => _thingId == null || thingId == _thingId;

  List<Todo> get _backlog => _scope == _TimelineScope.done
      ? const []
      : _household.backlogTodos.whereL((todo) => _isShown(todo.thingId));

  List<Todo> get _coming => _scope == _TimelineScope.done
      ? const []
      : _household.datedTodos.reversed.whereL(
          (todo) => _isShown(todo.thingId),
        );

  List<TimelineEvent> get _past => _scope == _TimelineScope.todo
      ? const []
      : _household.pastEvents.whereL((event) => _isShown(event.thingId));

  @override
  Widget build(BuildContext context) {
    final List<Todo> backlog = _backlog;
    final List<Todo> coming = _coming;
    final List<TimelineEvent> past = _past;
    return EPageList(
      children: [
        _filters(),
        ELayout.vSpace.md,
        if (backlog.isNotEmpty) _backlogCard(backlog),
        for (final (index, todo) in coming.indexed)
          _comingRow(todo, isFirst: index == 0),
        TodayLine(today: today, hasFuture: coming.isNotEmpty),
        if (past.isEmpty && _scope != _TimelineScope.todo)
          const SectionHint('Nothing logged yet.'),
        for (final (index, event) in past.indexed)
          _pastRow(event, isLast: index == past.length - 1),
      ],
    );
  }

  CalendarDay get today => widget.today;

  Widget _filters() => Wrap(
    spacing: ELayout.spaceSm,
    runSpacing: ELayout.spaceSm,
    children: [
      for (final scope in _TimelineScope.values)
        _chip(
          label: scope.label,
          isSelected: scope == _scope,
          onActivated: () => setState(() => _scope = scope),
        ),
      for (final thing in _household.things)
        _chip(
          label: thing.name,
          icon: thing.icon.glyph,
          isSelected: thing.id == _thingId,
          onActivated: () => setState(
            () => _thingId = thing.id == _thingId ? null : thing.id,
          ),
        ),
    ],
  );

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onActivated,
    IconData? icon,
  }) => EFilterChip(
    label: label,
    icon: icon,
    compact: true,
    color: isSelected ? EColors.accentGlow : EColors.textTertiary,
    selected: isSelected,
    onActivated: onActivated,
  );

  Widget _backlogCard(List<Todo> backlog) => HomeSection(
    title: 'Backlog, no date',
    children: [
      for (final todo in backlog)
        TodoRow(todo: todo, household: _household, today: today),
    ],
  );

  Widget _comingRow(Todo todo, {required bool isFirst}) => TimelineRail(
    dotColor: todo.isDueSoon(today) ? EColors.warning : EColors.textMuted,
    isFuture: true,
    startsLine: isFirst,
    child: TodoRow(todo: todo, household: _household, today: today),
  );

  Widget _pastRow(TimelineEvent event, {required bool isLast}) => TimelineRail(
    dotColor: event is EstimateReceived
        ? EColors.accentGlow
        : EColors.success,
    endsLine: isLast,
    child: EventRow(event: event, household: _household),
  );
}

/// The day that parts what is coming from what happened.
class const TodayLine({
  super.key,
  required final CalendarDay today,
  required final bool hasFuture,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TimelineRail(
    dotColor: EColors.accent,
    isEmphasized: true,
    startsLine: !hasFuture,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: ELayout.spaceSm),
      child: Row(
        children: [
          Text(
            'Today, ${today.caption}',
            style: EText.label.medium.withColor(EColors.accentGlow),
          ),
          ELayout.hSpace.sm,
          const Expanded(child: Divider(color: EColors.accent, height: 1)),
        ],
      ),
    ),
  );
}
