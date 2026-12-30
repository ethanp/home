import 'home_record.dart';
import 'thing_icon.dart';

/// How a thing is doing. Anything not good needs a decision.
enum ThingCondition() {
  good,
  aging,
  broken;

  bool get needsDecision => this != good;
}

/// Something at home that is looked after: an appliance, a car, a set of
/// filters. Its todos, log, estimates, facts and notes all point at it.
class const Thing({
  @override required final String id,
  required final String name,
  final ThingIcon icon = ThingIcon.other,
  final ThingCondition condition = ThingCondition.good,

  /// One line under the name, such as what is wrong with it.
  final String? statusLine,

  /// Knowingly put off: it still needs a decision, but not now.
  final bool isBacklogged = false,

  /// How much use it is likely to get, which weighs on paying to fix it.
  final String? expectedUse,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => Thing(
    id: row['id']! as String,
    name: row['name']! as String,
    icon: ThingIcon.named(row['icon'] as String?),
    condition: ThingCondition.values.firstWhere(
      (condition) => condition.name == row['condition'],
      orElse: () => ThingCondition.good,
    ),
    statusLine: row['status_line'] as String?,
    isBacklogged: row['is_backlogged'] == 1,
    expectedUse: row['expected_use'] as String?,
  );

  @override
  HomeTable get table => HomeTable.things;

  @override
  Map<String, Object?> get columns => {
    'name': name,
    'icon': icon.name,
    'condition': condition.name,
    'status_line': statusLine,
    'is_backlogged': isBacklogged ? 1 : 0,
    'expected_use': expectedUse,
  };

  Thing withDecision({
    required ThingCondition condition,
    required bool isBacklogged,
  }) => Thing(
    id: id,
    name: name,
    icon: icon,
    condition: condition,
    statusLine: statusLine,
    isBacklogged: isBacklogged,
    expectedUse: expectedUse,
  );
}

/// One thing worth looking up later, such as a model number or a filter size.
class const ThingFact({
  @override required final String id,
  required final String thingId,
  required final String label,
  required final String value,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => ThingFact(
    id: row['id']! as String,
    thingId: row['thing_id']! as String,
    label: row['label']! as String,
    value: row['fact_value']! as String,
  );

  @override
  HomeTable get table => HomeTable.thingFacts;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'label': label,
    'fact_value': value,
  };
}
