import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/todo.dart';
import '../forms/complete_todo_form.dart';
import '../forms/todo_form.dart';
import 'home_place.dart';

/// An open todo: a circle that marks it done, its title, and when it is due.
/// Tapping the row edits it.
class const TodoRow({
  super.key,
  required final Todo todo,
  required final Household household,
  required final CalendarDay today,

  /// False on the thing's own page, where its name would repeat the title.
  final bool showsThing = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => HomeNavigation.openForm<void>(context, TodoForm(todo: todo)),
    borderRadius: ELayout.borderRadiusSm,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          _doneCircle(context),
          ELayout.hSpace.sm,
          Expanded(child: _titleAndDetail()),
          ELayout.hSpace.sm,
          if (todo.dueOn != null) _dueColumn(),
        ],
      ),
    ),
  );

  Widget _doneCircle(BuildContext context) => IconButton(
    tooltip: 'Mark done',
    visualDensity: VisualDensity.compact,
    icon: Icon(
      Icons.radio_button_unchecked,
      size: ELayout.typeSize(20),
      color: _isSoon ? EColors.warning : EColors.textMuted,
    ),
    onPressed: () => HomeNavigation.openForm<void>(
      context,
      CompleteTodoForm(todo: todo),
    ),
  );

  Widget _titleAndDetail() {
    final String detail = [
      if (showsThing) ?household.thingById(todo.thingId)?.name,
      ?todo.repeat?.caption,
      if (todo.isBacklogged) ?todo.waitingReason,
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(todo.title, style: EText.label.medium),
        if (detail.isNotEmpty)
          Text(detail.capitalize, style: EText.label.small.muted),
      ],
    );
  }

  Widget _dueColumn() => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(todo.dueOn!.caption, style: EText.label.medium),
      Text(
        todo.dueOn!.countdownFrom(today),
        style: EText.label.small.withColor(
          _isSoon ? EColors.warning : EColors.textMuted,
        ),
      ),
    ],
  );

  bool get _isSoon => todo.isDueSoon(today);
}
