import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/repeat_interval.dart';
import 'form_fields.dart';

/// How often a todo comes back: a usual interval, or any number of months.
class const RepeatField({
  super.key,
  required final RepeatInterval? repeat,
  required final ValueChanged<RepeatInterval?> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isUnusual =
        repeat != null && !RepeatInterval.common.contains(repeat);
    return ChoiceChips<RepeatInterval?>(
      choices: const [null, ...RepeatInterval.common],
      labelOf: (choice) => choice?.caption.capitalize ?? 'Never',
      selected: repeat,
      onSelected: onChanged,
      trailing: [
        EFilterChip(
          label: isUnusual ? repeat!.caption.capitalize : 'Other',
          color: isUnusual ? EColors.accentGlow : EColors.textTertiary,
          selected: isUnusual,
          onActivated: () => _askMonths(context),
        ),
      ],
    );
  }

  Future<void> _askMonths(BuildContext context) async {
    final int? months = await showDialog<int>(
      context: context,
      builder: (_) => _MonthsDialog(initialMonths: repeat?.months),
    );
    if (months != null) onChanged(RepeatInterval(months));
  }
}

class const _MonthsDialog({required final int? initialMonths})
    extends StatefulWidget {
  @override
  State<_MonthsDialog> createState() => _MonthsDialogState();
}

class _MonthsDialogState() extends State<_MonthsDialog> {
  late final TextEditingController _months = TextEditingController(
    text: widget.initialMonths?.toString(),
  );

  @override
  void dispose() {
    _months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Every how many months?'),
    content: ETextField(
      controller: _months,
      autofocus: true,
      hintText: '2',
      keyboardType: TextInputType.number,
      onSubmitted: (_) => _submit(),
    ),
    actions: [TextButton(onPressed: _submit, child: const Text('Set'))],
  );

  void _submit() {
    final int? months = int.tryParse(_months.text.trim());
    if (months == null || months < 1 || months > RepeatInterval.maxMonths) {
      return;
    }
    Navigator.of(context).pop(months);
  }
}
