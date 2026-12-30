import 'dart:math' as math;

import 'package:ethan_utils/ethan_utils.dart';

/// How often a todo comes back, in whole months.
class const RepeatInterval(final int months) {
  static const quarterly = RepeatInterval(3);
  static const twiceYearly = RepeatInterval(6);
  static const yearly = RepeatInterval(12);
  static const common = [quarterly, twiceYearly, yearly];
  static const maxMonths = 240;

  /// The same day of the month, or that month's last day when it is shorter.
  CalendarDay after(CalendarDay day) => _shifted(day, months);

  CalendarDay before(CalendarDay day) => _shifted(day, -months);

  int daysEndingOn(CalendarDay due) => due.daysSince(before(due));

  /// `every month`, `every 3 months`, `every year`, `every 2 years`.
  String get caption {
    if (months % 12 == 0) {
      return months == 12 ? 'every year' : 'every ${months ~/ 12} years';
    }
    return months == 1 ? 'every month' : 'every $months months';
  }

  static CalendarDay _shifted(CalendarDay day, int byMonths) {
    final int monthIndex = day.year * 12 + day.month - 1 + byMonths;
    final int year = monthIndex ~/ 12;
    final int month = monthIndex % 12 + 1;
    final int lastDay = CalendarDay.of(year, month, 1).startOfNextMonth
        .plusDays(-1)
        .day;
    return CalendarDay.of(year, month, math.min(day.day, lastDay));
  }

  @override
  bool operator ==(Object other) =>
      other is RepeatInterval && other.months == months;

  @override
  int get hashCode => months.hashCode;
}
