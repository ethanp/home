import 'package:ethan_utils/ethan_utils.dart';

import 'business.dart';
import 'estimate.dart';
import 'home_note.dart';
import 'household.dart';
import 'log_entry.dart';
import 'thing.dart';
import 'todo.dart';

/// Every record whose text holds each word of a query, by kind.
class HomeSearch(final Household household, String query) {
  final List<String> _words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .whereL((word) => word.isNotEmpty);

  bool get isBlank => _words.isEmpty;

  bool get foundNothing =>
      things.isEmpty &&
      todos.isEmpty &&
      logEntries.isEmpty &&
      estimates.isEmpty &&
      businesses.isEmpty &&
      notes.isEmpty;

  late final List<Thing> things = household.things.whereL(
    (thing) => _matches([
      thing.name,
      thing.statusLine,
      thing.expectedUse,
      for (final fact in household.factsOf(thing.id)) ...[
        fact.label,
        fact.value,
      ],
    ]),
  );

  late final List<Todo> todos = household.todos.whereL(
    (todo) =>
        todo.isOpen &&
        _matches([
          todo.title,
          todo.note,
          todo.waitingReason,
          household.thingById(todo.thingId)?.name,
        ]),
  );

  late final List<LogEntry> logEntries = household.logEntries.whereL(
    (entry) => _matches([
      entry.title,
      entry.note,
      household.thingById(entry.thingId)?.name,
      household.businessById(entry.businessId)?.name,
    ]),
  )..sortOn((entry) => entry.happenedOn, descending: true);

  late final List<Estimate> estimates = household.estimates.whereL(
    (estimate) => _matches([
      estimate.title,
      estimate.note,
      household.thingById(estimate.thingId)?.name,
      household.businessById(estimate.businessId)?.name,
    ]),
  );

  late final List<Business> businesses = household.businesses.whereL(
    (business) => _matches([
      business.name,
      business.area,
      business.phone,
      business.address,
      business.website,
    ]),
  );

  late final List<HomeNote> notes = household.notes.whereL(
    (note) => _matches([
      note.body,
      household.thingById(note.thingId)?.name,
      household.businessById(note.businessId)?.name,
    ]),
  );

  bool _matches(List<String?> texts) {
    if (isBlank) return false;
    final String haystack = texts.nonNulls.join('\n').toLowerCase();
    return _words.every(haystack.contains);
  }
}
