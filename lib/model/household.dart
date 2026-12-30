import 'package:ethan_utils/ethan_utils.dart';

import 'business.dart';
import 'day_wording.dart';
import 'estimate.dart';
import 'home_note.dart';
import 'log_entry.dart';
import 'thing.dart';
import 'timeline_event.dart';
import 'todo.dart';

/// Everything the app knows, read from the database in one go. The lists are
/// small (one home), so every question is answered here instead of in SQL.
class const Household({
  final List<Thing> things = const [],
  final List<ThingFact> facts = const [],
  final List<Todo> todos = const [],
  final List<LogEntry> logEntries = const [],
  final List<Estimate> estimates = const [],
  final List<Business> businesses = const [],
  final List<ThingBusiness> thingBusinesses = const [],
  final List<HomeNote> notes = const [],
}) {
  bool get isEmpty =>
      things.isEmpty && todos.isEmpty && logEntries.isEmpty && notes.isEmpty;

  Thing? thingById(String? id) =>
      things.where((thing) => thing.id == id).firstOrNull;

  Business? businessById(String? id) =>
      businesses.where((business) => business.id == id).firstOrNull;

  /// Broken before aging, then by name.
  List<Thing> get thingsNeedingDecision => things
      .whereL((thing) => thing.condition.needsDecision)
    ..sort(
      (left, right) => left.condition == right.condition
          ? _byName(left, right)
          : right.condition.index.compareTo(left.condition.index),
    );

  List<Thing> get thingsInGoodShape =>
      things.whereL((thing) => !thing.condition.needsDecision)..sort(_byName);

  static int _byName(Thing left, Thing right) =>
      left.name.toLowerCase().compareTo(right.name.toLowerCase());

  /// Open todos with a date, soonest first.
  List<Todo> get datedTodos =>
      todos.whereL((todo) => todo.isOpen && todo.dueOn != null)
        ..sortOn((todo) => todo.dueOn!);

  List<Todo> get backlogTodos => todos.whereL((todo) => todo.isBacklogged);

  List<Todo> datedTodosOf(String thingId) =>
      datedTodos.whereL((todo) => todo.thingId == thingId);

  List<Todo> backlogTodosOf(String thingId) =>
      backlogTodos.whereL((todo) => todo.thingId == thingId);

  List<Todo> repeatingTodosOf(String thingId) =>
      datedTodosOf(thingId).whereL((todo) => todo.repeat != null);

  Todo? nextTodoOf(String thingId) => datedTodosOf(thingId).firstOrNull;

  List<ThingFact> factsOf(String thingId) =>
      facts.whereL((fact) => fact.thingId == thingId);

  /// Oldest first, so the first quote stays on the left.
  List<Estimate> estimatesOf(String thingId) =>
      estimates.whereL((estimate) => estimate.thingId == thingId);

  /// Latest first.
  List<HomeNote> notesOf({String? thingId, String? businessId}) =>
      notes.whereL(
        (note) => note.thingId == thingId && note.businessId == businessId,
      )..sortOn((note) => note.writtenOn, descending: true);

  /// Days [todo] was done, latest first.
  List<LogEntry> completionsOf(Todo todo) =>
      logEntries.whereL((entry) => entry.todoId == todo.id)
        ..sortOn((entry) => entry.happenedOn, descending: true);

  /// What happened, latest first: the log, and each dated estimate on the day
  /// it came in.
  List<TimelineEvent> get pastEvents => [
    ...logEntries.map(LoggedEvent.new),
    ...estimates
        .where((estimate) => estimate.receivedOn != null)
        .map(EstimateReceived.new),
  ]..sortOn((event) => event.day, descending: true);

  List<TimelineEvent> pastEventsOf({String? thingId, String? businessId}) =>
      pastEvents.whereL(
        (event) =>
            (thingId == null || event.thingId == thingId) &&
            (businessId == null || event.businessId == businessId),
      );

  /// Businesses linked to a thing, and any that visited or quoted for it.
  List<Business> businessesOf(String thingId) {
    final Set<String?> businessIds = {
      ...thingBusinesses
          .where((link) => link.thingId == thingId)
          .map((link) => link.businessId),
      ...pastEventsOf(thingId: thingId).map((event) => event.businessId),
      ...estimatesOf(thingId).map((estimate) => estimate.businessId),
    };
    return businesses.whereL((business) => businessIds.contains(business.id));
  }

  List<Thing> thingsWorkedOnBy(String businessId) => things.whereL(
    (thing) => businessesOf(
      thing.id,
    ).any((business) => business.id == businessId),
  );

  Map<String, List<Business>> get businessesByArea => ([
    ...businesses,
  ]..sortOn((business) => business.name.toLowerCase())).groupBy(
    (business) => business.area,
  );
}

extension ThingSummary on Household {
  /// One line on where [thing] stands: its own status line, else its
  /// estimates while a decision is open, else what is due next.
  String summaryOf(Thing thing, CalendarDay today) {
    if (thing.statusLine != null) return thing.statusLine!;
    final int estimateCount = estimatesOf(thing.id).length;
    if (thing.condition.needsDecision && estimateCount > 0) {
      final String estimates =
          '$estimateCount ${estimateCount == 1 ? 'estimate' : 'estimates'}';
      return thing.isBacklogged ? '$estimates, backlog' : estimates;
    }
    final Todo? nextTodo = nextTodoOf(thing.id);
    if (nextTodo != null) {
      return '${nextTodo.shortName} is next, '
          '${nextTodo.dueOn!.countdownFrom(today)}';
    }
    final int backlogCount = backlogTodosOf(thing.id).length;
    if (backlogCount > 0) return '$backlogCount without a date';
    return thing.isBacklogged ? 'In the backlog' : 'Nothing due';
  }
}
