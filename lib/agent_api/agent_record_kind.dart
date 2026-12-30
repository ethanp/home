import 'package:ethan_sync/ethan_sync.dart';

import '../model/business.dart';
import '../model/estimate.dart';
import '../model/home_note.dart';
import '../model/home_record.dart';
import '../model/household.dart';
import '../model/log_entry.dart';
import '../model/repeat_interval.dart';
import '../model/thing.dart';
import '../model/thing_icon.dart';
import '../model/todo.dart';

/// The kinds of record an agent can add, edit and delete, with the fields of
/// each. `scripts/home_mcp.mjs` offers the same fields as tool arguments.
class const AgentRecordKind({
  /// The path segment, such as `log-entries`.
  required final String path,
  required final String label,
  required final HomeTable table,
  required final List<AgentField> fields,
  required final HomeRecord Function(Map<String, Object?> row) fromRow,
  required final List<HomeRecord> Function(Household household) recordsIn,

  /// Column values a new record starts from.
  final Map<String, Object?> defaults = const {},
}) {
  static final things = AgentRecordKind(
    path: 'things',
    label: 'thing',
    table: HomeTable.things,
    fromRow: Thing.fromRow,
    recordsIn: (household) => household.things,
    defaults: {
      'icon': ThingIcon.other.name,
      'condition': ThingCondition.good.name,
      'is_backlogged': 0,
    },
    fields: [
      AgentField.text('name', 'name', isRequired: true),
      AgentField.oneOf('icon', 'icon', ThingIcon.values, isRequired: true),
      AgentField.oneOf(
        'condition',
        'condition',
        ThingCondition.values,
        isRequired: true,
      ),
      AgentField.text('statusLine', 'status_line'),
      AgentField.flag('isBacklogged', 'is_backlogged'),
      AgentField.text('expectedUse', 'expected_use'),
    ],
  );

  static final facts = AgentRecordKind(
    path: 'facts',
    label: 'fact',
    table: HomeTable.thingFacts,
    fromRow: ThingFact.fromRow,
    recordsIn: (household) => household.facts,
    fields: [
      _thing(isRequired: true),
      AgentField.text('label', 'label', isRequired: true),
      AgentField.text('value', 'fact_value', isRequired: true),
    ],
  );

  static final todos = AgentRecordKind(
    path: 'todos',
    label: 'todo',
    table: HomeTable.todos,
    fromRow: Todo.fromRow,
    recordsIn: (household) => household.todos,
    fields: [
      _thing(),
      AgentField.text('title', 'title', isRequired: true),
      AgentField.day('dueOn', 'due_on'),
      AgentField.wholeNumber(
        'repeatMonths',
        'repeat_months',
        min: 1,
        max: RepeatInterval.maxMonths,
      ),
      AgentField.text('waitingReason', 'waiting_reason'),
      AgentField.text('note', 'note'),
      AgentField.day('completedOn', 'completed_on'),
    ],
  );

  static final logEntries = AgentRecordKind(
    path: 'log-entries',
    label: 'log entry',
    table: HomeTable.logEntries,
    fromRow: LogEntry.fromRow,
    recordsIn: (household) => household.logEntries,
    fields: [
      _thing(),
      AgentField.reference('todoId', 'todo_id', HomeTable.todos),
      _business(),
      AgentField.text('title', 'title', isRequired: true),
      AgentField.day('happenedOn', 'happened_on', isRequired: true),
      AgentField.dollars('cost', 'cost_cents'),
      AgentField.text('note', 'note'),
    ],
  );

  static final estimates = AgentRecordKind(
    path: 'estimates',
    label: 'estimate',
    table: HomeTable.estimates,
    fromRow: Estimate.fromRow,
    recordsIn: (household) => household.estimates,
    defaults: const {'is_chosen': 0},
    fields: [
      _thing(isRequired: true),
      _business(),
      AgentField.text('title', 'title', isRequired: true),
      AgentField.dollars('amount', 'amount_cents'),
      AgentField.amount('retirementDelayMonths', 'retirement_delay_months'),
      AgentField.amount('expectedLifeYears', 'expected_life_years'),
      AgentField.day('receivedOn', 'received_on'),
      AgentField.text('note', 'note'),
      AgentField.flag('isChosen', 'is_chosen'),
    ],
  );

  static final businesses = AgentRecordKind(
    path: 'businesses',
    label: 'business',
    table: HomeTable.businesses,
    fromRow: Business.fromRow,
    recordsIn: (household) => household.businesses,
    fields: [
      AgentField.text('name', 'name', isRequired: true),
      AgentField.text('area', 'area', isRequired: true),
      AgentField.text('phone', 'phone'),
      AgentField.text('address', 'address'),
      AgentField.text('website', 'website'),
      AgentField.oneOf(
        'wouldUseAgain',
        'would_use_again',
        WouldUseAgain.values,
      ),
    ],
  );

  static final notes = AgentRecordKind(
    path: 'notes',
    label: 'note',
    table: HomeTable.notes,
    fromRow: HomeNote.fromRow,
    recordsIn: (household) => household.notes,
    fields: [
      _thing(),
      _business(),
      AgentField.text('body', 'body', isRequired: true),
      AgentField.day('writtenOn', 'written_on', isRequired: true),
    ],
  );

  static final List<AgentRecordKind> all = [
    things,
    facts,
    todos,
    logEntries,
    estimates,
    businesses,
    notes,
  ];

  static AgentField _thing({bool isRequired = false}) => AgentField.reference(
    'thingId',
    'thing_id',
    HomeTable.things,
    isRequired: isRequired,
  );

  static AgentField _business() =>
      AgentField.reference('businessId', 'business_id', HomeTable.businesses);

  HomeRecord recordIn(Household household, String id) =>
      recordsIn(household).firstWhere(
        (record) => record.id == id,
        orElse: () => throw ArgumentError('No $label has the id "$id".'),
      );

  /// A new record with an id of its own.
  HomeRecord created(Map<String, Object?> given, Household household) {
    final Map<String, Object?> columns = {
      ...defaults,
      ...fields.columnsFrom(given),
    };
    for (final field in fields) {
      if (field.isRequired && columns[field.column] == null) {
        throw ArgumentError('"${field.key}" is required.');
      }
    }
    return _checked({'id': HomeRecord.newId(), ...columns}, household);
  }

  HomeRecord edited(
    HomeRecord record,
    Map<String, Object?> changes,
    Household household,
  ) {
    if (changes.isEmpty) throw ArgumentError('Give at least one change.');
    return _checked({
      'id': record.id,
      ...record.columns,
      ...fields.columnsFrom(changes),
    }, household);
  }

  Map<String, Object?> encode(HomeRecord record) {
    final Map<String, Object?> columns = record.columns;
    return {
      'id': record.id,
      for (final field in fields)
        if (columns[field.column] case final Object stored)
          field.key: field.toJson(stored),
    };
  }

  /// The record a row makes, once everything it points at exists.
  HomeRecord _checked(Map<String, Object?> row, Household household) {
    for (final field in fields) {
      final Enum? table = field.refersTo;
      final Object? id = row[field.column];
      if (table == null || id == null) continue;
      all
          .firstWhere((kind) => kind.table == table)
          .recordIn(household, id as String);
    }
    return fromRow(row);
  }
}
