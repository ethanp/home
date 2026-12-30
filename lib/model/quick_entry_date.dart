import 'package:ethan_utils/ethan_utils.dart';

import 'repeat_interval.dart';

/// The day named in a typed line, and the line without it.
class const QuickEntryDate({
  required final CalendarDay? day,
  required final String remainingText,
}) {
  factory read(String line, {required CalendarDay today}) {
    for (final reader in _readers) {
      final RegExpMatch? match = reader.pattern.firstMatch(line);
      if (match == null) continue;
      final CalendarDay? day = reader.dayOf(match, today);
      if (day == null) continue;
      return QuickEntryDate(
        day: day,
        remainingText: line.replaceRange(match.start, match.end, ' ').trim(),
      );
    }
    return QuickEntryDate(day: null, remainingText: line.trim());
  }

  static const _monthNames = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];
  static const _weekdayNames = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  static final _readers = <_DateReader>[
    _DateReader(r'\b(today|yesterday|tomorrow)\b', (match, today) {
      return switch (match[1]!.toLowerCase()) {
        'yesterday' => today.plusDays(-1),
        'tomorrow' => today.plusDays(1),
        _ => today,
      };
    }),
    _DateReader(r'\b(\d{1,3}) (day|week|month)s? ago\b', (match, today) {
      return _shifted(today, match, direction: -1);
    }),
    _DateReader(r'\bin (\d{1,3}) (day|week|month)s?\b', (match, today) {
      return _shifted(today, match, direction: 1);
    }),
    _DateReader(
      r'\b(?:on |by )?(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]* '
      r'(\d{1,2})(?:st|nd|rd|th)?(?:,? (\d{4}))?\b',
      (match, today) => _nearest(
        today,
        month: _monthNames.indexOf(match[1]!.toLowerCase()) + 1,
        day: int.parse(match[2]!),
        year: match[3],
      ),
    ),
    _DateReader(
      r'\b(?:on |by )?(\d{1,2})/(\d{1,2})(?:/(\d{4}))?\b',
      (match, today) => _nearest(
        today,
        month: int.parse(match[1]!),
        day: int.parse(match[2]!),
        year: match[3],
      ),
    ),
    _DateReader(
      r'\b(last|this|next|on|by) (mon|tue|wed|thu|fri|sat|sun)[a-z]*\b',
      (match, today) => _weekday(
        today,
        weekday: _weekdayNames.indexOf(match[2]!.toLowerCase()) + 1,
        isPast: match[1]!.toLowerCase() == 'last',
      ),
    ),
  ];

  static CalendarDay _shifted(
    CalendarDay today,
    RegExpMatch match, {
    required int direction,
  }) {
    final int count = int.parse(match[1]!);
    return switch (match[2]!.toLowerCase()) {
      'day' => today.plusDays(direction * count),
      'week' => today.plusDays(direction * count * 7),
      _ when count == 0 => today,
      _ when direction < 0 => RepeatInterval(count).before(today),
      _ => RepeatInterval(count).after(today),
    };
  }

  /// Without a year, the date closest to [today]. Null for a day that does
  /// not exist.
  static CalendarDay? _nearest(
    CalendarDay today, {
    required int month,
    required int day,
    required String? year,
  }) {
    if (month < 1 || month > 12 || day < 1) return null;
    final List<int> years = year == null
        ? [today.year - 1, today.year, today.year + 1]
        : [int.parse(year)];
    final List<CalendarDay> candidates = years
        .map((candidateYear) => CalendarDay.of(candidateYear, month, day))
        .whereL((candidate) => candidate.month == month);
    if (candidates.isEmpty) return null;
    return candidates.reduce(
      (left, right) =>
          left.daysSince(today).abs() <= right.daysSince(today).abs()
          ? left
          : right,
    );
  }

  static CalendarDay _weekday(
    CalendarDay today, {
    required int weekday,
    required bool isPast,
  }) {
    final int todayWeekday = today.localMidnight.weekday;
    final int daysAhead = (weekday - todayWeekday + 7) % 7;
    if (!isPast) return today.plusDays(daysAhead == 0 ? 7 : daysAhead);
    return today.plusDays(daysAhead == 0 ? -7 : daysAhead - 7);
  }
}

class _DateReader(
  String pattern,
  final CalendarDay? Function(RegExpMatch match, CalendarDay today) dayOf,
) {
  final RegExp pattern = RegExp(pattern, caseSensitive: false);
}
