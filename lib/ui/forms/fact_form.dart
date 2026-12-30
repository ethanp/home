import 'package:ethan_ui/ethan_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/home_record.dart';
import '../../model/thing.dart';
import 'form_fields.dart';
import 'form_shell.dart';

/// Adds a fact about a thing, or edits [fact].
class const FactForm({
  super.key,
  required final String thingId,
  final ThingFact? fact,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<FactForm> createState() => _FactFormState();
}

class _FactFormState() extends HomeFormState<FactForm> {
  late final TextEditingController _label = textController(widget.fact?.label);
  late final TextEditingController _value = textController(widget.fact?.value);

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.fact == null ? 'New fact' : 'Edit fact',
    onDelete: widget.fact == null ? null : () => delete(widget.fact!),
    onSave: saveWhen(
      _label.filledText != null && _value.filledText != null,
      _save,
    ),
    children: [
      LabeledField(
        label: 'What',
        child: ETextField(
          controller: _label,
          hintText: 'Filter size',
          autofocus: widget.fact == null,
        ),
      ),
      LabeledField(
        label: 'Value',
        child: ETextField(
          controller: _value,
          hintText: '16 x 25 x 1',
          maxLines: null,
        ),
      ),
    ],
  );

  void _save() {
    final fact = ThingFact(
      id: widget.fact?.id ?? HomeRecord.newId(),
      thingId: widget.thingId,
      label: _label.filledText!,
      value: _value.filledText!,
    );
    writeAndClose((dao) => dao.save([fact]));
  }
}
