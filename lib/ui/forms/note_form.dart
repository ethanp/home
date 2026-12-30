import 'package:ethan_ui/ethan_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/home_note.dart';
import '../../model/home_record.dart';
import 'form_shell.dart';

/// Writes a note on a thing or a business, or edits [note].
class const NoteForm({
  super.key,
  final HomeNote? note,
  final String? thingId,
  final String? businessId,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState() extends HomeFormState<NoteForm> {
  late final TextEditingController _body = textController(widget.note?.body);

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.note == null ? 'New note' : 'Edit note',
    onDelete: widget.note == null ? null : () => delete(widget.note!),
    onSave: saveWhen(_body.filledText != null, _save),
    children: [
      ETextField(controller: _body, autofocus: true, maxLines: null),
    ],
  );

  void _save() {
    final note = HomeNote(
      id: widget.note?.id ?? HomeRecord.newId(),
      thingId: widget.note?.thingId ?? widget.thingId,
      businessId: widget.note?.businessId ?? widget.businessId,
      body: _body.filledText!,
      writtenOn: widget.note?.writtenOn ?? ref.read(todayProvider),
    );
    writeAndClose((dao) => dao.save([note]));
  }
}
