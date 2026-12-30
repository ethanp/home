import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_dao.dart';
import '../../data/home_providers.dart';
import '../../model/home_note.dart';
import '../../model/home_record.dart';
import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/log_entry.dart';
import '../../model/quick_entry.dart';
import '../../model/thing.dart';
import '../../model/todo.dart';
import 'form_fields.dart';
import 'form_shell.dart';
import 'thing_form.dart';
import '../shared/home_place.dart';

/// "What happened?": one typed line, read into a log entry, a todo or a note.
/// Shows what it would save, and saves only on the button.
class const QuickEntryForm({super.key, final String? withinThingId})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<QuickEntryForm> createState() => _QuickEntryFormState();
}

class _QuickEntryFormState() extends HomeFormState<QuickEntryForm> {
  late final TextEditingController _line = textController();
  QuickEntryKind? _chosenKind;
  Thing? _chosenThing;

  @override
  Widget build(BuildContext context) {
    final Household household =
        ref.watch(householdProvider).value ?? const Household();
    final CalendarDay today = ref.watch(todayProvider);
    final entry = QuickEntry.read(
      _line.text,
      household: household,
      today: today,
      chosenKind: _chosenKind,
      chosenThing: _chosenThing,
      withinThingId: widget.withinThingId,
    );
    final bool hasText = entry.title.isNotEmpty;
    return FormShell(
      title: 'What happened?',
      onSave: saveWhen(hasText, () => _save(entry, today)),
      children: [
        ETextField(
          controller: _line,
          autofocus: true,
          maxLines: null,
          hintText: 'Changed the air filters yesterday',
        ),
        ELayout.vSpace.lg,
        LabeledField(label: 'Save it as', child: _kindControl(entry.kind)),
        if (hasText) ...[
          _willSave(entry, household, today),
          ELayout.vSpace.lg,
          _otherThings(entry, household),
        ],
      ],
    );
  }

  Widget _kindControl(QuickEntryKind kind) => ESegmentedControl(
    segments: const [
      ESegment(icon: Icons.check, label: 'Done'),
      ESegment(icon: Icons.radio_button_unchecked, label: 'To do'),
      ESegment(icon: Icons.notes, label: 'Note'),
    ],
    selectedIndex: kind.index,
    onSelected: (index) =>
        setState(() => _chosenKind = QuickEntryKind.values[index]),
  );

  Widget _willSave(QuickEntry entry, Household household, CalendarDay today) =>
      ECard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Will save', style: EText.sectionTitle),
            ELayout.vSpace.sm,
            _reading('Thing', entry.thing?.name ?? 'The whole home'),
            if (entry.matchedWords != null)
              _reading('', 'Matched from "${entry.matchedWords}"', isAside: true),
            ...switch (entry.kind) {
              QuickEntryKind.done => _doneLines(entry, today),
              QuickEntryKind.todo => [
                _reading('Todo', entry.title),
                _reading('Due', entry.day?.caption ?? 'No date, goes in backlog'),
              ],
              QuickEntryKind.note => [_reading('Note', _line.text.trim())],
            },
          ],
        ),
      );

  List<Widget> _doneLines(QuickEntry entry, CalendarDay today) {
    final Todo? todo = entry.finishedTodo;
    return [
      _reading('Log', entry.logTitle),
      _reading(
        'Date',
        entry.day == today ? 'Today, ${today.caption}' : entry.day!.caption,
      ),
      if (todo?.repeat != null)
        _reading(
          'Next one',
          '${todo!.repeat!.after(entry.day!).caption}, ${todo.repeat!.caption}',
        ),
      if (todo != null && todo.repeat == null)
        _reading('Finishes', todo.title),
      if (entry.business != null) _reading('Who', entry.business!.name),
      if (entry.costCents != null)
        _reading('Cost', formatCents(entry.costCents!)),
    ];
  }

  Widget _reading(String label, String value, {bool isAside = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: ELayout.typeSize(72),
          child: Text(label, style: EText.body.small.muted),
        ),
        Expanded(
          child: Text(
            value,
            style: isAside ? EText.label.small.muted : EText.label.medium,
          ),
        ),
      ],
    ),
  );

  Widget _otherThings(QuickEntry entry, Household household) => LabeledField(
    label: entry.thing == null
        ? 'About a thing?'
        : 'Not ${entry.thing!.name.toLowerCase()}?',
    child: ChoiceChips<Thing>(
      choices: household.things.whereL((thing) => thing.id != entry.thing?.id),
      labelOf: (thing) => thing.name,
      iconOf: (thing) => thing.icon.glyph,
      selected: null,
      onSelected: (thing) => setState(() => _chosenThing = thing),
      trailing: [
        AddChip(
          label: 'New thing',
          onActivated: () async {
            final Thing? added = await HomeNavigation.openForm<Thing>(
              context,
              const ThingForm(),
            );
            if (added != null && mounted) setState(() => _chosenThing = added);
          },
        ),
      ],
    ),
  );

  void _save(QuickEntry entry, CalendarDay today) {
    writeAndClose(switch (entry.kind) {
      QuickEntryKind.done => (dao) => _saveDone(dao, entry),
      QuickEntryKind.todo => (dao) => dao.save([
        Todo(
          id: HomeRecord.newId(),
          thingId: entry.thing?.id,
          title: entry.title,
          dueOn: entry.day,
        ),
      ]),
      QuickEntryKind.note => (dao) => dao.save([
        HomeNote(
          id: HomeRecord.newId(),
          thingId: entry.thing?.id,
          body: _line.text.trim(),
          writtenOn: today,
        ),
      ]),
    });
  }

  Future<void> _saveDone(HomeDao dao, QuickEntry entry) {
    final logEntry = LogEntry(
      id: HomeRecord.newId(),
      thingId: entry.thing?.id,
      todoId: entry.finishedTodo?.id,
      businessId: entry.business?.id,
      title: entry.logTitle,
      happenedOn: entry.day!,
      costCents: entry.costCents,
    );
    return entry.finishedTodo == null
        ? dao.save([logEntry])
        : dao.completeTodo(entry.finishedTodo!, logEntry);
  }
}
