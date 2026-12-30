import 'package:ethan_utils/ethan_utils.dart';

import 'home_record.dart';
import 'iso_day.dart';

/// What a fix would cost, and what paying for it would mean.
class const Estimate({
  @override required final String id,
  required final String thingId,
  final String? businessId,

  /// What it repairs.
  required final String title,
  final int? amountCents,

  /// How much later retirement would come after paying this.
  final double? retirementDelayMonths,

  /// How long the fix is expected to last.
  final double? expectedLifeYears,
  final CalendarDay? receivedOn,
  final String? note,
  final bool isChosen = false,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => Estimate(
    id: row['id']! as String,
    thingId: row['thing_id']! as String,
    businessId: row['business_id'] as String?,
    title: row['title']! as String,
    amountCents: row['amount_cents'] as int?,
    retirementDelayMonths: (row['retirement_delay_months'] as num?)?.toDouble(),
    expectedLifeYears: (row['expected_life_years'] as num?)?.toDouble(),
    receivedOn: (row['received_on'] as String?)?.asCalendarDay,
    note: row['note'] as String?,
    isChosen: row['is_chosen'] == 1,
  );

  @override
  HomeTable get table => HomeTable.estimates;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'business_id': businessId,
    'title': title,
    'amount_cents': amountCents,
    'retirement_delay_months': retirementDelayMonths,
    'expected_life_years': expectedLifeYears,
    'received_on': receivedOn?.isoDate,
    'note': note,
    'is_chosen': isChosen ? 1 : 0,
  };

  /// What paying for it would mean beyond the price, one line each.
  List<String> get consequences => [
    if (retirementDelayMonths != null)
      'Retire ${_counted(retirementDelayMonths!, 'month')} later',
    if (expectedLifeYears != null)
      'Lasts about ${_counted(expectedLifeYears!, 'year')}',
  ];

  static String _counted(double count, String unit) {
    final String number = count == count.roundToDouble()
        ? '${count.round()}'
        : '$count';
    return '$number ${count == 1 ? unit : '${unit}s'}';
  }

  Estimate withChosen({required bool isChosen}) => Estimate(
    id: id,
    thingId: thingId,
    businessId: businessId,
    title: title,
    amountCents: amountCents,
    retirementDelayMonths: retirementDelayMonths,
    expectedLifeYears: expectedLifeYears,
    receivedOn: receivedOn,
    note: note,
    isChosen: isChosen,
  );
}
