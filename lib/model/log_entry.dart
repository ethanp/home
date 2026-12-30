import 'package:ethan_utils/ethan_utils.dart';

import 'home_record.dart';
import 'iso_day.dart';

/// Something that happened, on a day.
class const LogEntry({
  @override required final String id,
  final String? thingId,

  /// The todo this finished, if any.
  final String? todoId,
  final String? businessId,
  required final String title,
  required final CalendarDay happenedOn,
  final int? costCents,
  final String? note,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => LogEntry(
    id: row['id']! as String,
    thingId: row['thing_id'] as String?,
    todoId: row['todo_id'] as String?,
    businessId: row['business_id'] as String?,
    title: row['title']! as String,
    happenedOn: (row['happened_on']! as String).asCalendarDay!,
    costCents: row['cost_cents'] as int?,
    note: row['note'] as String?,
  );

  @override
  HomeTable get table => HomeTable.logEntries;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'todo_id': todoId,
    'business_id': businessId,
    'title': title,
    'happened_on': happenedOn.isoDate,
    'cost_cents': costCents,
    'note': note,
  };
}
