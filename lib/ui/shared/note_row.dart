import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/home_note.dart';
import '../../model/day_wording.dart';
import '../forms/note_form.dart';
import 'home_place.dart';

class const NoteRow({super.key, required final HomeNote note})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => HomeNavigation.openForm<void>(context, NoteForm(note: note)),
    borderRadius: ELayout.borderRadiusSm,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(note.body, style: EText.body.small.primary)),
          ELayout.hSpace.sm,
          Text(note.writtenOn.caption, style: EText.label.small.muted),
        ],
      ),
    ),
  );
}
