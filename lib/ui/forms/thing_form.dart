import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/home_record.dart';
import '../../model/thing.dart';
import '../../model/thing_icon.dart';
import '../shared/home_place.dart';
import 'form_fields.dart';
import 'form_shell.dart';

/// Adds a thing, or edits [thing]. Closes with the saved [Thing]. Facts and
/// repeating jobs are added on its page.
class const ThingForm({super.key, final Thing? thing})
    extends ConsumerStatefulWidget {
  /// Adds a thing, then goes to its page for its todos, facts and the rest.
  static Future<void> addAndShow(BuildContext context) async {
    final Thing? added = await HomeNavigation.openForm<Thing>(
      context,
      const ThingForm(),
    );
    if (added == null || !context.mounted) return;
    HomeNavigation.show(context, ThingPlace(added.id));
  }

  @override
  ConsumerState<ThingForm> createState() => _ThingFormState();
}

class _ThingFormState() extends HomeFormState<ThingForm> {
  late final TextEditingController _name = textController(widget.thing?.name);
  late final TextEditingController _statusLine = textController(
    widget.thing?.statusLine,
  );
  late final TextEditingController _expectedUse = textController(
    widget.thing?.expectedUse,
  );
  late ThingIcon _icon = widget.thing?.icon ?? ThingIcon.other;
  late ThingCondition _condition =
      widget.thing?.condition ?? ThingCondition.good;
  late bool _isBacklogged = widget.thing?.isBacklogged ?? false;

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.thing == null ? 'New thing' : 'Edit thing',
    onDelete: widget.thing == null ? null : () => delete(widget.thing!),
    onSave: saveWhen(_name.filledText != null, _save),
    children: [
      LabeledField(
        label: 'Name',
        child: ETextField(
          controller: _name,
          hintText: 'Water heater',
          autofocus: widget.thing == null,
        ),
      ),
      LabeledField(
        label: 'Icon',
        child: ChoiceChips<ThingIcon>(
          choices: ThingIcon.values,
          labelOf: (icon) => icon.nameAsCapitalizedWords,
          iconOf: (icon) => icon.glyph,
          selected: _icon,
          onSelected: (icon) => setState(() => _icon = icon),
        ),
      ),
      LabeledField(
        label: 'Condition',
        child: ChoiceChips<ThingCondition>(
          choices: ThingCondition.values,
          labelOf: (condition) => condition.nameAsCapitalizedWords,
          selected: _condition,
          onSelected: (condition) => setState(() => _condition = condition),
        ),
      ),
      LabeledField(
        label: 'In a few words',
        isOptional: true,
        child: ETextField(
          controller: _statusLine,
          hintText: 'What is going on with it',
        ),
      ),
      if (_condition.needsDecision) ..._decisionFields(),
    ],
  );

  List<Widget> _decisionFields() => [
    LabeledField(
      label: 'Deciding',
      child: ChoiceChips<bool>(
        choices: const [false, true],
        labelOf: (isBacklogged) => isBacklogged ? 'Backlog' : 'Now',
        selected: _isBacklogged,
        onSelected: (isBacklogged) =>
            setState(() => _isBacklogged = isBacklogged),
      ),
    ),
    LabeledField(
      label: 'How much use will it get?',
      isOptional: true,
      child: ETextField(controller: _expectedUse),
    ),
  ];

  void _save() {
    final thing = Thing(
      id: widget.thing?.id ?? HomeRecord.newId(),
      name: _name.filledText!,
      icon: _icon,
      condition: _condition,
      statusLine: _statusLine.filledText,
      isBacklogged: _condition.needsDecision && _isBacklogged,
      expectedUse: _expectedUse.filledText,
    );
    writeAndClose((dao) => dao.save([thing]), result: thing);
  }
}
