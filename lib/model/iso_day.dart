import 'package:ethan_utils/ethan_utils.dart';

/// Reads the `YYYY-MM-DD` text that dates are stored and exchanged as.
extension IsoDay on String {
  static final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Null when this is not a date that exists, such as `2026-02-30`.
  CalendarDay? get asCalendarDay {
    final RegExpMatch? match = _isoDate.firstMatch(trim());
    if (match == null) return null;
    final CalendarDay day = CalendarDay.of(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    return day.isoDate == trim() ? day : null;
  }
}

extension DayWording on CalendarDay {
  /// `Jan 4`, with the year when it is not the current one.
  String get caption => localMidnight.monthDayCaption;

  /// `6 days`, `today`, `3 days late`, counted from [today].
  String countdownFrom(CalendarDay today) {
    final int daysLeft = daysSince(today);
    return switch (daysLeft) {
      0 => 'today',
      1 => 'tomorrow',
      > 0 => '$daysLeft days',
      -1 => '1 day late',
      _ => '${-daysLeft} days late',
    };
  }
}
