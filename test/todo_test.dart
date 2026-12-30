import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/model/day_wording.dart';
import 'package:home/model/repeat_interval.dart';
import 'package:home/model/todo.dart';

void main() {
  test('an interval keeps the day of the month where that month has it', () {
    expect(
      RepeatInterval.quarterly.after(CalendarDay.of(2026, 11, 30)),
      CalendarDay.of(2027, 2, 28),
    );
    expect(
      RepeatInterval.yearly.before(CalendarDay.of(2027, 1, 4)),
      CalendarDay.of(2026, 1, 4),
    );
    expect(
      RepeatInterval.twiceYearly.after(CalendarDay.of(2026, 7, 15)),
      CalendarDay.of(2027, 1, 15),
    );
  });

  test('a repeating todo comes back, a single one is finished', () {
    final CalendarDay day = CalendarDay.of(2027, 1, 4);
    final repeating = Todo(
      id: 'a',
      title: 'Change air filters',
      dueOn: day,
      repeat: RepeatInterval.quarterly,
    );
    expect(repeating.doneOn(day).dueOn, CalendarDay.of(2027, 4, 4));
    expect(repeating.doneOn(day).isOpen, isTrue);
    final once = Todo(id: 'b', title: 'Fix gate', dueOn: day);
    expect(once.doneOn(day).completedOn, day);
  });

  test('titles read as a subject and as something done', () {
    String done(String title) => Todo(id: 'a', title: title).doneTitle;
    expect(done('Change air filters'), 'Air filters changed');
    expect(done('Renew the permit'), 'Permit renewed');
    expect(done('Tire rotation'), 'Tire rotation done');
    expect(
      const Todo(id: 'a', title: 'Change HVAC filters').shortName,
      'HVAC',
    );
  });

  test('a ring empties as the due date nears', () {
    final CalendarDay due = CalendarDay.of(2027, 4, 1);
    final todo = Todo(
      id: 'a',
      title: 'Clean',
      dueOn: due,
      repeat: RepeatInterval.quarterly,
    );
    expect(todo.remainingFraction(CalendarDay.of(2027, 1, 1)), 1);
    expect(todo.remainingFraction(due), 0);
    expect(todo.remainingFraction(due.plusDays(9)), 0);
    expect(due.countdownFrom(due.plusDays(1)), '1 day late');
  });

  test('only dates that exist are read', () {
    expect('2026-02-28'.asCalendarDay, CalendarDay.of(2026, 2, 28));
    expect('2026-02-30'.asCalendarDay, isNull);
    expect('Feb 28'.asCalendarDay, isNull);
  });
}
