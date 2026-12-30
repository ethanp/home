import 'dart:io';

import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/data/home_dao.dart';
import 'package:home/data/home_schema.dart';
import 'package:home/model/estimate.dart';
import 'package:home/model/home_record.dart';
import 'package:home/model/household.dart';
import 'package:home/model/log_entry.dart';
import 'package:home/model/thing.dart';
import 'package:powersync/sqlite_async.dart';

import 'support/sample_household.dart';

void main() {
  final CalendarDay today = CalendarDay.of(2027, 3, 10);
  final sample = SampleHousehold(today);
  late SqliteDatabase database;
  late HomeDao dao;

  setUp(() async {
    database = await RealDataSnapshot(
      Directory('test/no_snapshot'),
    ).openWith(homeSchema);
    dao = HomeDao(database);
    await dao.save(sample.records);
  });
  tearDown(() => database.close());

  test('every record reads back as it was saved', () async {
    final Household household = await dao.readHousehold();
    final Map<String, HomeRecord> stored = {
      for (final record in [
        ...household.things,
        ...household.facts,
        ...household.todos,
        ...household.logEntries,
        ...household.estimates,
        ...household.businesses,
        ...household.notes,
      ])
        record.id: record,
    };
    for (final record in sample.records) {
      expect(stored[record.id]?.columns, record.columns, reason: record.id);
    }
  });

  test('the schema mirrors every table and column of init.sql', () {
    final String initSql = File('db/init.sql').readAsStringSync();
    for (final table in homeSchema.tables) {
      final String body = RegExp(
        'CREATE TABLE IF NOT EXISTS ${table.name} \\((.*?)\\n\\);',
        dotAll: true,
      ).firstMatch(initSql)![1]!;
      final List<String> columns = RegExp(
        r'^    (\w+) ',
        multiLine: true,
      ).allMatches(body).mapL((match) => match[1]!);
      expect(columns, ['id', ...table.columns.map((column) => column.name)]);
    }
    expect(
      homeSchema.tables.map((table) => table.name),
      HomeTable.values.map((table) => table.tableName),
    );
  });

  test('completing a repeating todo logs it and moves its date', () async {
    await dao.completeTodo(
      sample.airFilters,
      LogEntry(
        id: 'now',
        thingId: 'filters',
        todoId: 'air-filters',
        title: 'Air filters changed',
        happenedOn: today,
      ),
    );
    final Household household = await dao.readHousehold();
    final todo = household.todos.firstWhere((todo) => todo.id == 'air-filters');
    expect(todo.dueOn, CalendarDay.of(2027, 6, 10));
    expect(household.completionsOf(todo).first.id, 'now');
  });

  test('saving again updates in place and keeps created_at', () async {
    Future<Map<String, Object?>> row() =>
        database.get("SELECT * FROM things WHERE id = 'fence'");
    final before = await row();
    await dao.save([
      SampleHousehold.fence.withDecision(
        condition: ThingCondition.good,
        isBacklogged: false,
      ),
    ]);
    final after = await row();
    expect(after['condition'], 'good');
    expect(after['created_at'], before['created_at']);
  });

  test('removing a thing keeps its log and notes', () async {
    await dao.remove(SampleHousehold.waterHeater);
    await dao.remove(SampleHousehold.filters);
    final Household household = await dao.readHousehold();
    expect(household.estimates, isEmpty);
    expect(household.facts, isEmpty);
    expect(household.todos.map((todo) => todo.thingId), isNot(contains('filters')));
    expect(household.logEntries, hasLength(4));
    expect(household.notes, hasLength(1));
    final row = await database.get("SELECT * FROM things WHERE id = 'filters'");
    expect(row['is_deleted'], 1);
  });

  test('a watcher hears of every change', () async {
    final households = dao.watchHousehold().map(
      (household) => household.estimates.length,
    );
    final heard = expectLater(households, emitsThrough(3));
    await dao.save([
      const Estimate(id: 'third', thingId: 'fence', title: 'New posts'),
    ]);
    await heard;
  });
}
