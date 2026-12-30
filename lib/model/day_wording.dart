import 'package:ethan_utils/ethan_utils.dart';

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
