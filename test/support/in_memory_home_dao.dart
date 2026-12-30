import 'dart:async';

import 'package:ethan_utils/ethan_utils.dart';
import 'package:home/data/home_dao.dart';
import 'package:home/model/home_record.dart';
import 'package:home/model/household.dart';
import 'package:home/model/log_entry.dart';
import 'package:home/model/todo.dart';

/// Stands in for the database in widget tests, whose fake clock stalls
/// SQLite. `home_dao_test.dart` covers the real one.
class InMemoryHomeDao(List<HomeRecord> records) implements HomeDao {
  final Map<String, HomeRecord> _records = {
    for (final record in records) record.id: record,
  };
  final StreamController<Household> _changes = StreamController.broadcast();

  Household get household => Household(
    things: _all(),
    facts: _all(),
    todos: _all(),
    logEntries: _all(),
    estimates: _all(),
    businesses: _all(),
    thingBusinesses: _all(),
    notes: _all(),
  );

  List<Row> _all<Row extends HomeRecord>() =>
      _records.values.whereType<Row>().toList();

  @override
  Future<Household> readHousehold() async => household;

  @override
  Stream<Household> watchHousehold() async* {
    yield household;
    yield* _changes.stream;
  }

  @override
  Future<void> save(List<HomeRecord> records) async {
    for (final record in records) {
      _records[record.id] = record;
    }
    _changes.add(household);
  }

  @override
  Future<void> remove(HomeRecord record) async {
    _records.remove(record.id);
    _changes.add(household);
  }

  @override
  Future<void> completeTodo(
    Todo todo,
    LogEntry entry, {
    CalendarDay? nextDueOn,
  }) => save([entry, todo.doneOn(entry.happenedOn, nextDueOn: nextDueOn)]);
}
