import 'package:ethan_utils/ethan_utils.dart';
import 'package:powersync/sqlite_async.dart';

import '../model/business.dart';
import '../model/estimate.dart';
import '../model/home_note.dart';
import '../model/home_record.dart';
import '../model/household.dart';
import '../model/log_entry.dart';
import '../model/thing.dart';
import '../model/todo.dart';

/// Reads and writes the synced tables. Removed rows are kept with
/// `is_deleted`, so the removal reaches every device.
class HomeDao(final SqliteConnection _localDatabase) {
  /// Emits now and after every change, local or synced.
  Stream<Household> watchHousehold() {
    final String touchesEveryTable = HomeTable.values
        .map((table) => '(SELECT COUNT(*) FROM ${table.tableName})')
        .join(', ');
    return _localDatabase
        .watch('SELECT $touchesEveryTable')
        .asyncMap((_) => readHousehold());
  }

  Future<Household> readHousehold() =>
      _localDatabase.readTransaction((tx) async {
        Future<List<Row>> all<Row>(
          HomeTable table,
          Row Function(Map<String, Object?>) fromRow,
        ) async => (await tx.getAll(
          'SELECT * FROM ${table.tableName} WHERE is_deleted = 0 '
          'ORDER BY created_at, id',
        )).mapL(fromRow);

        return Household(
          things: await all(HomeTable.things, Thing.fromRow),
          facts: await all(HomeTable.thingFacts, ThingFact.fromRow),
          todos: await all(HomeTable.todos, Todo.fromRow),
          logEntries: await all(HomeTable.logEntries, LogEntry.fromRow),
          estimates: await all(HomeTable.estimates, Estimate.fromRow),
          businesses: await all(HomeTable.businesses, Business.fromRow),
          thingBusinesses: await all(
            HomeTable.thingBusinesses,
            ThingBusiness.fromRow,
          ),
          notes: await all(HomeTable.notes, HomeNote.fromRow),
        );
      });

  /// Adds each record, or replaces the one with its id, all or none.
  Future<void> save(List<HomeRecord> records) =>
      _localDatabase.writeTransaction((tx) async {
        for (final record in records) {
          await _saveIn(tx, record);
        }
      });

  /// Removes [record] and what only makes sense beside it: a thing's facts,
  /// estimates and open todos go with it, its log and notes stay as history.
  Future<void> remove(HomeRecord record) =>
      _localDatabase.writeTransaction((tx) async {
        await _removeWhere(tx, record.table, 'id = ?', record.id);
        switch (record.table) {
          case HomeTable.things:
            for (final table in const [
              HomeTable.thingFacts,
              HomeTable.estimates,
              HomeTable.thingBusinesses,
            ]) {
              await _removeWhere(tx, table, 'thing_id = ?', record.id);
            }
            await _removeWhere(
              tx,
              HomeTable.todos,
              'thing_id = ? AND completed_on IS NULL',
              record.id,
            );
          case HomeTable.businesses:
            await _removeWhere(
              tx,
              HomeTable.thingBusinesses,
              'business_id = ?',
              record.id,
            );
          case _:
        }
      });

  /// Logs [todo] as done on [entry]'s day and moves it to [nextDueOn], or
  /// finishes it when it does not repeat.
  Future<void> completeTodo(
    Todo todo,
    LogEntry entry, {
    CalendarDay? nextDueOn,
  }) => save([entry, todo.doneOn(entry.happenedOn, nextDueOn: nextDueOn)]);

  Future<void> _saveIn(SqliteWriteContext tx, HomeRecord record) async {
    final String tableName = record.table.tableName;
    final String now = _now();
    final Map<String, Object?> columns = {
      ...record.columns,
      'updated_at': now,
      'is_deleted': 0,
    };
    final existingRow = await tx.getOptional(
      'SELECT id FROM $tableName WHERE id = ?',
      [record.id],
    );
    if (existingRow != null) {
      await tx.execute(
        'UPDATE $tableName SET '
        '${columns.keys.map((column) => '$column = ?').join(', ')} '
        'WHERE id = ?',
        [...columns.values, record.id],
      );
      return;
    }
    await tx.execute(
      'INSERT INTO $tableName (id, created_at, ${columns.keys.join(', ')}) '
      'VALUES (?, ?${', ?' * columns.length})',
      [record.id, now, ...columns.values],
    );
  }

  Future<void> _removeWhere(
    SqliteWriteContext tx,
    HomeTable table,
    String condition,
    String id,
  ) => tx.execute(
    'UPDATE ${table.tableName} SET is_deleted = 1, updated_at = ? '
    'WHERE $condition AND is_deleted = 0',
    [_now(), id],
  );

  static String _now() => DateTime.now().toUtc().toIso8601String();
}
