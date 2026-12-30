import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/day_wording.dart';

/// A form's label over its control.
class const LabeledField({
  super.key,
  required final String label,
  required final Widget child,
  final bool isOptional = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ELayout.spaceLg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: EText.label.medium,
            children: [
              if (isOptional)
                TextSpan(text: '  optional', style: EText.label.small.muted),
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

/// One choice out of a few words.
class const ChoiceChips<Choice>({
  super.key,
  required final List<Choice> choices,
  required final String Function(Choice choice) labelOf,
  required final Choice? selected,
  required final ValueChanged<Choice> onSelected,
  final IconData Function(Choice choice)? iconOf,

  /// Chips after the choices, such as one that adds a choice.
  final List<Widget> trailing = const [],
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ELayout.spaceSm,
    runSpacing: ELayout.spaceSm,
    children: [
      for (final choice in choices)
        EFilterChip(
          label: labelOf(choice),
          icon: iconOf?.call(choice),
          color: choice == selected
              ? EColors.accentGlow
              : EColors.textTertiary,
          selected: choice == selected,
          onActivated: () => onSelected(choice),
        ),
      ...trailing,
    ],
  );
}

/// The `+ Business` kind of chip.
class const AddChip({
  super.key,
  required final String label,
  required final VoidCallback onActivated,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => EFilterChip(
    label: label,
    icon: Icons.add,
    color: EColors.textMuted,
    selected: false,
    onActivated: onActivated,
  );
}

/// A day, by shortcut or from a calendar.
class const DayField({
  super.key,
  required final CalendarDay? day,
  required final CalendarDay today,
  required final ValueChanged<CalendarDay> onChanged,

  /// Whether Today and Yesterday are offered, for something that happened.
  final bool offersRecentDays = true,
}) extends StatelessWidget {
  static const _yearsEitherWay = 30;

  @override
  Widget build(BuildContext context) {
    final CalendarDay yesterday = today.plusDays(-1);
    final bool isPicked =
        day != null &&
        !(offersRecentDays && (day == today || day == yesterday));
    return Wrap(
      spacing: ELayout.spaceSm,
      runSpacing: ELayout.spaceSm,
      children: [
        if (offersRecentDays) ...[
          _dayChip('Today', today),
          _dayChip('Yesterday', yesterday),
        ],
        EFilterChip(
          label: isPicked ? day!.caption : 'Pick a date',
          icon: Icons.calendar_today_outlined,
          color: isPicked ? EColors.accentGlow : EColors.textTertiary,
          selected: isPicked,
          onActivated: () => _pickFromCalendar(context),
        ),
      ],
    );
  }

  Widget _dayChip(String label, CalendarDay chipDay) => EFilterChip(
    label: label,
    color: day == chipDay ? EColors.accentGlow : EColors.textTertiary,
    selected: day == chipDay,
    onActivated: () => onChanged(chipDay),
  );

  Future<void> _pickFromCalendar(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (day ?? today).localMidnight,
      firstDate: DateTime(today.year - _yearsEitherWay),
      lastDate: offersRecentDays
          ? today.localMidnight
          : DateTime(today.year + _yearsEitherWay),
    );
    if (picked != null) onChanged(picked.calendarDay);
  }
}
