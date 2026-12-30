import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/model/household.dart';
import 'package:home/model/quick_entry.dart';

import 'support/in_memory_home_dao.dart';
import 'support/sample_household.dart';

void main() {
  final CalendarDay today = CalendarDay.of(2027, 3, 10);
  final Household household = InMemoryHomeDao(
    SampleHousehold(today).records,
  ).household;
  QuickEntry read(String line) =>
      QuickEntry.read(line, household: household, today: today);

  test('work that was done finishes the todo it names', () {
    final entry = read('Changed the air filters yesterday');
    expect(entry.kind, QuickEntryKind.done);
    expect(entry.finishedTodo?.id, 'air-filters');
    expect(entry.thing?.id, 'filters');
    expect(entry.logTitle, 'Air filters changed');
    expect(entry.day, CalendarDay.of(2027, 3, 9));
  });

  test('a price, a date and a business come out of the title', () {
    final entry = read(
      r'Bicycle chain replaced by corner bike shop on Feb 3 for $1,234.50',
    );
    expect(entry.costCents, 123450);
    expect(entry.day, CalendarDay.of(2027, 2, 3));
    expect(entry.business?.id, 'bike-shop');
    expect(entry.thing?.id, 'bicycle');
    expect(entry.title, 'Bicycle chain replaced by corner bike shop');
    expect(entry.finishedTodo, isNull);
  });

  test('a future date or an instruction is a todo', () {
    final need = read('need to oil the bicycle in 2 weeks');
    expect(need.kind, QuickEntryKind.todo);
    expect(need.title, 'Oil the bicycle');
    expect(need.day, CalendarDay.of(2027, 3, 24));
    final undated = read('Fix the gate');
    expect(undated.kind, QuickEntryKind.todo);
    expect(undated.day, isNull);
    expect(undated.thing, isNull);
  });

  test('a corrected thing and kind win over the words', () {
    final entry = QuickEntry.read(
      'Changed the air filters',
      household: household,
      today: today,
      chosenKind: QuickEntryKind.note,
      chosenThing: SampleHousehold.bicycle,
    );
    expect(entry.kind, QuickEntryKind.note);
    expect(entry.thing?.id, 'bicycle');
    expect(entry.finishedTodo, isNull);
  });

  test('dates read without a year are the closest ones', () {
    expect(read('Oil 12/28').day, CalendarDay.of(2026, 12, 28));
    expect(read('Oil last monday').day, CalendarDay.of(2027, 3, 8));
    expect(read('Oil 3 months ago').day, CalendarDay.of(2026, 12, 10));
    expect(read('Painted 2/30 white').day, today);
  });

  test('words that name nothing match nothing', () {
    final entry = read('Changed the porch light');
    expect(entry.thing, isNull);
    expect(entry.finishedTodo, isNull);
  });
}
