import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/home_record.dart';
import '../../model/log_entry.dart';
import '../../model/todo.dart';
import '../shared/household_builder.dart';
import 'form_fields.dart';
import 'form_shell.dart';
import 'record_pickers.dart';

/// Adds something that happened, or edits [entry]. Given [finishedTodo] it
/// records a past date of that repeating todo without moving its next one.
class const LogEntryForm({
  super.key,
  final LogEntry? entry,
  final String? thingId,
  final String? businessId,
  final Todo? finishedTodo,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<LogEntryForm> createState() => _LogEntryFormState();
}

class _LogEntryFormState() extends HomeFormState<LogEntryForm> {
  late final CalendarDay _today = ref.read(todayProvider);
  late final TextEditingController _title = textController(
    widget.entry?.title ?? widget.finishedTodo?.doneTitle,
  );
  late final TextEditingController _cost = textController(_storedCost);
  late final TextEditingController _note = textController(widget.entry?.note);
  late String? _thingId = widget.entry?.thingId ?? widget.thingId;
  late String? _todoId = widget.entry?.todoId ?? widget.finishedTodo?.id;
  late String? _businessId = widget.entry?.businessId ?? widget.businessId;
  late CalendarDay? _happenedOn =
      widget.entry?.happenedOn ??
      (widget.finishedTodo == null ? _today : null);

  String? get _storedCost {
    final int? costCents = widget.entry?.costCents;
    return costCents == null ? null : (costCents / 100).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.entry != null
        ? 'Edit log entry'
        : widget.finishedTodo != null
        ? 'Add a past date'
        : 'Log something',
    onDelete: widget.entry == null ? null : () => delete(widget.entry!),
    onSave: saveWhen(
      _title.filledText != null &&
          _happenedOn != null &&
          !_cost.holdsBadNumber,
      _save,
    ),
    children: [
      if (_todoId != null) _finishedTodoField(),
      LabeledField(
        label: 'What happened',
        child: ETextField(controller: _title, hintText: 'Oil changed'),
      ),
      LabeledField(
        label: 'When',
        child: DayField(
          day: _happenedOn,
          today: _today,
          onChanged: (day) => setState(() => _happenedOn = day),
        ),
      ),
      if (_todoId == null)
        LabeledField(
          label: 'Thing',
          child: ThingPicker(
            thingId: _thingId,
            onChanged: (id) => setState(() => _thingId = id),
          ),
        ),
      LabeledField(
        label: 'Who did it',
        child: BusinessPicker(
          businessId: _businessId,
          noneLabel: 'Me',
          onChanged: (id) => setState(() => _businessId = id),
        ),
      ),
      LabeledField(
        label: 'Cost',
        isOptional: true,
        child: MoneyField(controller: _cost),
      ),
      LabeledField(
        label: 'Note',
        isOptional: true,
        child: ETextField(controller: _note, maxLines: null),
      ),
    ],
  );

  /// Which of the thing's repeating todos this was; the title follows.
  Widget _finishedTodoField() => HouseholdBuilder(
    builder: (context, household, _) {
      final List<Todo> repeating = _thingId == null
          ? const []
          : household.repeatingTodosOf(_thingId!);
      if (repeating.length < 2) return const SizedBox.shrink();
      return LabeledField(
        label: 'Which one',
        child: ChoiceChips<String>(
          choices: repeating.mapL((todo) => todo.id),
          labelOf: (id) =>
              repeating.firstWhere((todo) => todo.id == id).shortName,
          selected: _todoId,
          onSelected: (id) => setState(() {
            _todoId = id;
            _title.text = repeating
                .firstWhere((todo) => todo.id == id)
                .doneTitle;
          }),
        ),
      );
    },
  );

  void _save() {
    final entry = LogEntry(
      id: widget.entry?.id ?? HomeRecord.newId(),
      thingId: _thingId,
      todoId: _todoId,
      businessId: _businessId,
      title: _title.filledText!,
      happenedOn: _happenedOn!,
      costCents: _cost.filledCents,
      note: _note.filledText,
    );
    writeAndClose((dao) => dao.save([entry]));
  }
}
