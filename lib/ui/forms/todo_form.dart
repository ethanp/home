import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/home_record.dart';
import '../../model/repeat_interval.dart';
import '../../model/todo.dart';
import 'form_fields.dart';
import 'form_shell.dart';
import 'record_pickers.dart';
import 'repeat_field.dart';

/// Adds a todo, or edits [todo].
class const TodoForm({
  super.key,
  final Todo? todo,
  final String? thingId,
  final bool startsRepeating = false,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<TodoForm> createState() => _TodoFormState();
}

class _TodoFormState() extends HomeFormState<TodoForm> {
  late final CalendarDay _today = ref.read(todayProvider);
  late final TextEditingController _title = textController(widget.todo?.title);
  late final TextEditingController _note = textController(widget.todo?.note);
  late final TextEditingController _waitingReason = textController(
    widget.todo?.waitingReason,
  );
  late String? _thingId = widget.todo?.thingId ?? widget.thingId;
  late CalendarDay? _dueOn = widget.todo?.dueOn;
  late bool _isDated = widget.todo == null || widget.todo!.dueOn != null;
  late RepeatInterval? _repeat =
      widget.todo?.repeat ??
      (widget.startsRepeating ? RepeatInterval.quarterly : null);

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.todo == null ? 'New todo' : 'Edit todo',
    onDelete: widget.todo == null ? null : () => delete(widget.todo!),
    onSave: saveWhen(
      _title.filledText != null && (!_isDated || _dueOn != null),
      _save,
    ),
    children: [
      LabeledField(
        label: 'What',
        child: ETextField(
          controller: _title,
          hintText: 'Change air filters',
          autofocus: widget.todo == null,
        ),
      ),
      LabeledField(
        label: 'Thing',
        child: ThingPicker(
          thingId: _thingId,
          onChanged: (id) => setState(() => _thingId = id),
        ),
      ),
      LabeledField(
        label: 'When',
        child: ESegmentedControl(
          segments: const [
            ESegment(icon: Icons.event, label: 'Has a date'),
            ESegment(icon: Icons.inbox_outlined, label: 'Backlog'),
          ],
          selectedIndex: _isDated ? 0 : 1,
          onSelected: (index) => setState(() => _isDated = index == 0),
        ),
      ),
      if (_isDated) ..._dateFields() else _waitingReasonField(),
      LabeledField(
        label: 'Note',
        isOptional: true,
        child: ETextField(controller: _note, maxLines: null),
      ),
    ],
  );

  List<Widget> _dateFields() => [
    LabeledField(
      label: 'Due',
      child: DayField(
        day: _dueOn,
        today: _today,
        offersRecentDays: false,
        onChanged: (day) => setState(() => _dueOn = day),
      ),
    ),
    LabeledField(
      label: 'Repeat',
      child: RepeatField(
        repeat: _repeat,
        onChanged: (repeat) => setState(() => _repeat = repeat),
      ),
    ),
  ];

  Widget _waitingReasonField() => LabeledField(
    label: 'Why is it waiting?',
    isOptional: true,
    child: ETextField(controller: _waitingReason, maxLines: null),
  );

  void _save() {
    final todo = Todo(
      id: widget.todo?.id ?? HomeRecord.newId(),
      thingId: _thingId,
      title: _title.filledText!,
      dueOn: _isDated ? _dueOn : null,
      repeat: _isDated ? _repeat : null,
      waitingReason: _isDated ? null : _waitingReason.filledText,
      note: _note.filledText,
    );
    writeAndClose((dao) => dao.save([todo]));
  }
}
