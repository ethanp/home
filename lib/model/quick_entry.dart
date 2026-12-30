import 'package:ethan_utils/ethan_utils.dart';

import 'business.dart';
import 'household.dart';
import 'quick_entry_date.dart';
import 'thing.dart';
import 'todo.dart';

enum QuickEntryKind() {
  done,
  todo,
  note;

  String get label => this == todo ? 'To do' : name.capitalize;
}

/// What a line typed into "What happened?" looks like it means. Nothing is
/// saved from it until the person has seen the reading.
class const QuickEntry({
  required final QuickEntryKind kind,

  /// The typed line without its date and price.
  required final String title,
  final Thing? thing,

  /// The words of the line that pointed at [thing].
  final String? matchedWords,

  /// The open todo this finishes.
  final Todo? finishedTodo,
  final Business? business,
  final int? costCents,

  /// The day it happened, or is due. Null for a todo without a date.
  final CalendarDay? day,
}) {
  /// Reads [line]. [chosenKind] and [chosenThing] are corrections the person
  /// made, and win over what the words suggest.
  factory read(
    String line, {
    required Household household,
    required CalendarDay today,
    QuickEntryKind? chosenKind,
    Thing? chosenThing,
    String? withinThingId,
  }) {
    final date = QuickEntryDate.read(line, today: today);
    final RegExpMatch? price = _price.firstMatch(date.remainingText);
    final String title = date.remainingText
        .replaceFirst(_price, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'[\s,.]+$'), '')
        .trim();
    final kind = chosenKind ?? _kindOf(line, date.day, today);
    final words = _WordMatch(title);
    final Thing? fixedThing =
        chosenThing ?? household.thingById(withinThingId);
    final Todo? todo = words.best(
      household.todos.where(
        (todo) =>
            todo.isOpen && (fixedThing == null || todo.thingId == fixedThing.id),
      ),
      (todo) => todo.title,
      minimumWords: 2,
    );
    final Thing? thing =
        fixedThing ??
        household.thingById(todo?.thingId) ??
        words.best(household.things, (thing) => thing.name);
    return QuickEntry(
      kind: kind,
      title: _titled(title, kind),
      thing: thing,
      matchedWords: fixedThing != null
          ? null
          : todo?.title.toLowerCase() ?? thing?.name.toLowerCase(),
      finishedTodo: kind == QuickEntryKind.done ? todo : null,
      business: words.best(
        household.businesses,
        (business) => business.name,
        minimumWords: 2,
      ),
      costCents: price == null
          ? null
          : price[1]!.replaceAll(',', '').asCents,
      day: date.day ?? (kind == QuickEntryKind.todo ? null : today),
    );
  }

  static final _price = RegExp(r'(?:\bfor\s+)?\$\s?(\d[\d,]*(?:\.\d{1,2})?)');
  static final _todoOpening = RegExp(
    r'^(?:i\s+)?(?:need|have|remember|remind me|got)\s+to\s+',
    caseSensitive: false,
  );
  static final _imperative = RegExp(
    r'^(?:change|replace|clean|check|renew|service|schedule|call|buy|get|fix|'
    r'order|book)\b',
    caseSensitive: false,
  );

  String get logTitle => finishedTodo?.doneTitle ?? title;

  static QuickEntryKind _kindOf(
    String line,
    CalendarDay? day,
    CalendarDay today,
  ) {
    if (day != null && day.isAfter(today)) return QuickEntryKind.todo;
    return _todoOpening.hasMatch(line.trim()) ||
            _imperative.hasMatch(line.trim())
        ? QuickEntryKind.todo
        : QuickEntryKind.done;
  }

  static String _titled(String title, QuickEntryKind kind) =>
      (kind == QuickEntryKind.todo
              ? title.replaceFirst(_todoOpening, '')
              : title)
          .capitalize;
}

/// Finds the record a line is about by the words they share.
class _WordMatch(String line) {
  static const _fillers = {
    'the', 'and', 'for', 'with', 'from', 'need', 'change', 'changed',
    'replace', 'replaced', 'clean', 'cleaned', 'check', 'checked', 'renew',
    'renewed', 'service', 'serviced', 'schedule', 'got', 'get', 'new', 'old',
  };

  final Set<String> _lineWords = _meaningful(line);

  /// The candidate sharing the most words, if it shares [minimumWords] or its
  /// whole name. An even tie finds nothing: a wrong guess is worse than none.
  Candidate? best<Candidate>(
    Iterable<Candidate> candidates,
    String Function(Candidate) nameOf, {
    int minimumWords = 1,
  }) {
    Candidate? winner;
    var mostShared = 0;
    var isTied = false;
    for (final candidate in candidates) {
      final Set<String> nameWords = _meaningful(nameOf(candidate));
      final int shared = nameWords.intersection(_lineWords).length;
      if (shared == 0) continue;
      if (shared < minimumWords && shared < nameWords.length) continue;
      if (shared == mostShared) isTied = true;
      if (shared <= mostShared) continue;
      winner = candidate;
      mostShared = shared;
      isTied = false;
    }
    return isTied ? null : winner;
  }

  /// Lowercase words, singular, without the ones that name no subject. Words
  /// of two letters count, since `AC` is one.
  static Set<String> _meaningful(String text) => text
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((word) => word.length > 1 && !_fillers.contains(word))
      .map(
        (word) => word.length > 3 && word.endsWith('s')
            ? word.substring(0, word.length - 1)
            : word,
      )
      .toSet();
}
