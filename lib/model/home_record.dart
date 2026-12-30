import 'package:uuid/uuid.dart';

/// The synced tables, named as `db/init.sql` names them.
enum HomeTable(final String tableName) {
  things('things'),
  thingFacts('thing_facts'),
  todos('todos'),
  logEntries('log_entries'),
  estimates('estimates'),
  businesses('businesses'),
  thingBusinesses('thing_businesses'),
  notes('notes'),
}

/// One row the person keeps: a thing, a todo, a log entry, and so on.
abstract class const HomeRecord() {
  String get id;
  HomeTable get table;

  /// Every product column but the id and the bookkeeping ones
  /// (`created_at`, `updated_at`, `is_deleted`), which the DAO writes.
  Map<String, Object?> get columns;

  static String newId() => const Uuid().v4();
}
