import 'package:ethan_utils/ethan_utils.dart';

import '../model/home_record.dart';
import '../model/iso_day.dart';
import '../model/repeat_interval.dart';

/// One field of a record as the agent API names it, tied to its column.
/// [toColumn] checks a given value and returns what the row stores.
class const AgentField({
  required final String key,
  required final String column,
  required final Object Function(Object given) toColumn,
  final Object Function(Object stored) toJson = _same,
  final bool isRequired = false,

  /// The table [toColumn]'s value is an id in, if it points at a record.
  final HomeTable? refersTo,
}) {
  factory text(String key, String column, {bool isRequired = false}) =>
      AgentField(
        key: key,
        column: column,
        isRequired: isRequired,
        toColumn: (given) => given is String && given.trim().isNotEmpty
            ? given.trim()
            : throw ArgumentError('"$key" must be text.'),
      );

  factory oneOf(
    String key,
    String column,
    List<Enum> choices, {
    bool isRequired = false,
  }) => AgentField(
    key: key,
    column: column,
    isRequired: isRequired,
    toColumn: (given) => choices.any((choice) => choice.name == given)
        ? given
        : throw ArgumentError(
            '"$key" must be one of '
            '${choices.map((choice) => choice.name).join(', ')}.',
          ),
  );

  factory day(String key, String column, {bool isRequired = false}) =>
      AgentField(
        key: key,
        column: column,
        isRequired: isRequired,
        toColumn: (given) => given is String && given.asCalendarDay != null
            ? given.trim()
            : throw ArgumentError('"$key" must be a date like 2026-03-08.'),
      );

  factory flag(String key, String column) => AgentField(
    key: key,
    column: column,
    isRequired: true,
    toColumn: (given) => given is bool
        ? (given ? 1 : 0)
        : throw ArgumentError('"$key" must be true or false.'),
    toJson: (stored) => stored == 1,
  );

  /// Dollars in JSON, cents in the row.
  factory dollars(String key, String column) => AgentField(
    key: key,
    column: column,
    toColumn: (given) => given is num && given >= 0
        ? (given * 100).round()
        : throw ArgumentError('"$key" must be an amount in dollars.'),
    toJson: (stored) => (stored as int) / 100,
  );

  factory amount(String key, String column) => AgentField(
    key: key,
    column: column,
    toColumn: (given) => given is num && given >= 0
        ? given.toDouble()
        : throw ArgumentError('"$key" must be a number, 0 or more.'),
  );

  factory months(String key, String column) => AgentField(
    key: key,
    column: column,
    toColumn: (given) =>
        given is int && given >= 1 && given <= RepeatInterval.maxMonths
        ? given
        : throw ArgumentError(
            '"$key" must be whole months, 1 to ${RepeatInterval.maxMonths}.',
          ),
  );

  factory reference(
    String key,
    String column,
    HomeTable refersTo, {
    bool isRequired = false,
  }) => AgentField(
    key: key,
    column: column,
    isRequired: isRequired,
    refersTo: refersTo,
    toColumn: (given) => given is String
        ? given
        : throw ArgumentError('"$key" must be an id.'),
  );

  static Object _same(Object value) => value;

  Object? columnValueOf(Object? given) {
    if (given != null) return toColumn(given);
    if (isRequired) throw ArgumentError('"$key" cannot be empty.');
    return null;
  }
}

extension AgentFieldList on List<AgentField> {
  /// The columns [given] sets. An unknown key is refused, so a typo is not
  /// mistaken for a saved value.
  Map<String, Object?> columnsFrom(Map<String, Object?> given) {
    final Set<String> unknown = given.keys.toSet().difference(
      map((field) => field.key).toSet(),
    );
    if (unknown.isNotEmpty) {
      throw ArgumentError(
        'Unknown: ${unknown.join(', ')}. '
        'Use ${mapL((field) => field.key).join(', ')}.',
      );
    }
    return {
      for (final field in this)
        if (given.containsKey(field.key))
          field.column: field.columnValueOf(given[field.key]),
    };
  }
}
