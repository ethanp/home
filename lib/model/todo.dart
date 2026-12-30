import 'package:ethan_utils/ethan_utils.dart';

import 'home_record.dart';
import 'iso_day.dart';
import 'repeat_interval.dart';

/// Something to do, on a date or in the backlog. One with a [repeat] is never
/// completed: finishing it logs the work and moves [dueOn] on.
class const Todo({
  @override required final String id,
  final String? thingId,
  required final String title,

  /// Null in the backlog.
  final CalendarDay? dueOn,
  final RepeatInterval? repeat,

  /// Why it sits in the backlog.
  final String? waitingReason,
  final String? note,
  final CalendarDay? completedOn,
}) extends HomeRecord {
  /// Close enough that the date is shown as a warning.
  static const soonDays = 7;

  static final _leadingVerb = RegExp(
    r'^(change|replace|clean|check|renew|service|do|get|schedule)\s+(the\s+)?',
    caseSensitive: false,
  );
  static final _trailingFilter = RegExp(r'\s+filters?$', caseSensitive: false);

  factory fromRow(Map<String, Object?> row) {
    final int? repeatMonths = row['repeat_months'] as int?;
    return Todo(
      id: row['id']! as String,
      thingId: row['thing_id'] as String?,
      title: row['title']! as String,
      dueOn: (row['due_on'] as String?)?.asCalendarDay,
      repeat: repeatMonths == null ? null : RepeatInterval(repeatMonths),
      waitingReason: row['waiting_reason'] as String?,
      note: row['note'] as String?,
      completedOn: (row['completed_on'] as String?)?.asCalendarDay,
    );
  }

  @override
  HomeTable get table => HomeTable.todos;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'title': title,
    'due_on': dueOn?.isoDate,
    'repeat_months': repeat?.months,
    'waiting_reason': waitingReason,
    'note': note,
    'completed_on': completedOn?.isoDate,
  };

  bool get isOpen => completedOn == null;
  bool get isBacklogged => isOpen && dueOn == null;

  bool isDueSoon(CalendarDay today) =>
      dueOn != null && dueOn!.daysSince(today) <= soonDays;

  /// The subject alone, for a ring or a column: `Change air filters` → `Air`.
  String get shortName {
    final String subject = title
        .replaceFirst(_leadingVerb, '')
        .replaceFirst(_trailingFilter, '');
    return (subject.isEmpty ? title : subject).capitalize;
  }

  /// How the work reads once done: `Change air filters` → `Air filters
  /// changed`. A title that starts with no known verb gets ` done`.
  String get doneTitle {
    final RegExpMatch? match = _leadingVerb.firstMatch(title);
    final String? pastTense = switch (match?[1]?.toLowerCase()) {
      'change' => 'changed',
      'replace' => 'replaced',
      'clean' => 'cleaned',
      'check' => 'checked',
      'renew' => 'renewed',
      'service' => 'serviced',
      _ => null,
    };
    if (pastTense == null) return '$title done';
    return '${title.substring(match!.end).capitalize} $pastTense';
  }

  /// The part of a repeating todo's interval still ahead of [today], from 1
  /// just after it was done to 0 once it is due.
  double remainingFraction(CalendarDay today) {
    if (dueOn == null || repeat == null) return 0;
    final int daysLeft = dueOn!.daysSince(today);
    return (daysLeft / repeat!.daysEndingOn(dueOn!)).clamp(0.0, 1.0);
  }

  /// This todo after being done on [day]: due again on [nextDueOn] when it
  /// repeats, otherwise finished.
  Todo doneOn(CalendarDay day, {CalendarDay? nextDueOn}) => Todo(
    id: id,
    thingId: thingId,
    title: title,
    dueOn: repeat == null ? dueOn : nextDueOn ?? repeat!.after(day),
    repeat: repeat,
    waitingReason: waitingReason,
    note: note,
    completedOn: repeat == null ? day : null,
  );
}
