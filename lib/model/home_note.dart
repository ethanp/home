import 'package:ethan_utils/ethan_utils.dart';

import 'home_record.dart';
import 'iso_day.dart';

/// A note on a thing, a business, or neither (the home as a whole).
class const HomeNote({
  @override required final String id,
  final String? thingId,
  final String? businessId,
  required final String body,
  required final CalendarDay writtenOn,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => HomeNote(
    id: row['id']! as String,
    thingId: row['thing_id'] as String?,
    businessId: row['business_id'] as String?,
    body: row['body']! as String,
    writtenOn: (row['written_on']! as String).asCalendarDay!,
  );

  @override
  HomeTable get table => HomeTable.notes;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'business_id': businessId,
    'body': body,
    'written_on': writtenOn.isoDate,
  };
}
