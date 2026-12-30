import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/home_record.dart';
import '../../model/log_entry.dart';
import '../../model/todo.dart';
import 'form_fields.dart';
import 'form_shell.dart';
import 'record_pickers.dart';

/// Mark done: when, by whom, what it cost, and when it comes round again.
class const CompleteTodoForm({super.key, required final Todo todo})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<CompleteTodoForm> createState() => _CompleteTodoFormState();
}

class _CompleteTodoFormState() extends HomeFormState<CompleteTodoForm> {
  late final CalendarDay _today = ref.read(todayProvider);
  late CalendarDay _happenedOn = _today;
  String? _businessId;
  late final TextEditingController _title = textController(
    widget.todo.doneTitle,
  );
  late final TextEditingController _cost = textController();
  late final TextEditingController _note = textController();

  /// Set once the person picks a date over the usual interval.
  CalendarDay? _pickedNextDueOn;

  CalendarDay? get _nextDueOn =>
      _pickedNextDueOn ?? widget.todo.repeat?.after(_happenedOn);

  @override
  Widget build(BuildContext context) => FormShell(
    title: 'Mark done',
    saveLabel: 'Save to log',
    onSave: saveWhen(
      _title.filledText != null && !_cost.holdsBadNumber,
      _save,
    ),
    children: [
      LabeledField(
        label: 'What was done',
        child: ETextField(controller: _title),
      ),
      LabeledField(
        label: 'When',
        child: DayField(
          day: _happenedOn,
          today: _today,
          onChanged: (day) => setState(() => _happenedOn = day),
        ),
      ),
      if (widget.todo.repeat != null)
        LabeledField(
          label: 'Next one, ${widget.todo.repeat!.caption}',
          child: DayField(
            day: _nextDueOn,
            today: _today,
            offersRecentDays: false,
            onChanged: (day) => setState(() => _pickedNextDueOn = day),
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
        child: ETextField(
          controller: _note,
          hintText: 'Size, brand, anything to remember',
          maxLines: null,
        ),
      ),
    ],
  );

  void _save() {
    final entry = LogEntry(
      id: HomeRecord.newId(),
      thingId: widget.todo.thingId,
      todoId: widget.todo.id,
      businessId: _businessId,
      title: _title.filledText!,
      happenedOn: _happenedOn,
      costCents: _cost.filledCents,
      note: _note.filledText,
    );
    writeAndClose(
      (dao) => dao.completeTodo(widget.todo, entry, nextDueOn: _nextDueOn),
    );
  }
}
