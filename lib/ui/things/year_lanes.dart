import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/repeat_interval.dart';
import '../../model/todo.dart';

/// One lane per repeating todo across twelve months around today: a solid dot
/// each day it was done, a hollow one where it is due next.
class const YearLanes({
  super.key,
  required final List<Todo> todos,
  required final Household household,
  required final CalendarDay today,
}) extends StatelessWidget {
  static const _laneHeight = 28.0;
  static const _monthInitials = 'JFMAMJJASOND';
  static const _monthCount = 12;
  static const _pastMonths = RepeatInterval(8);

  CalendarDay get _firstDay => _pastMonths.before(today.startOfMonth);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final todo in todos)
        _labelled(
          Text(
            todo.shortName,
            style: EText.label.small.tertiary,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(
            height: _laneHeight,
            child: CustomPaint(painter: _lanePainter(todo)),
          ),
        ),
      _labelled(const SizedBox.shrink(), _months()),
    ],
  );

  Widget _labelled(Widget label, Widget lane) => Row(
    children: [
      SizedBox(width: ELayout.typeSize(104), child: label),
      ELayout.hSpace.sm,
      Expanded(child: lane),
    ],
  );

  Widget _months() => Row(
    children: [
      for (var offset = 0; offset < _monthCount; offset++)
        Expanded(
          child: Text(
            _monthInitials[(_firstDay.month - 1 + offset) % 12],
            style: EText.label.small.muted,
            textAlign: TextAlign.center,
          ),
        ),
    ],
  );

  _LanePainter _lanePainter(Todo todo) => _LanePainter(
    doneAt: [
      for (final entry in household.completionsOf(todo))
        ?_fractionAt(entry.happenedOn),
    ],
    dueAt: todo.dueOn == null ? null : _fractionAt(todo.dueOn!),
    todayAt: _fractionAt(today)!,
  );

  /// Where [day] falls across the lane, or null outside its months. Months
  /// take equal widths, as their initials do.
  double? _fractionAt(CalendarDay day) {
    final int monthsIn =
        (day.year - _firstDay.year) * 12 + day.month - _firstDay.month;
    if (monthsIn < 0 || monthsIn >= _monthCount) return null;
    final int daysInMonth = day.startOfNextMonth.daysSince(day.startOfMonth);
    return (monthsIn + (day.day - 0.5) / daysInMonth) / _monthCount;
  }
}

class _LanePainter({
  required final List<double> doneAt,
  required final double? dueAt,
  required final double todayAt,
}) extends CustomPainter {
  static const _dotRadius = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.height / 2;
    canvas.drawLine(
      Offset(0, middle),
      Offset(size.width, middle),
      Paint()
        ..color = EColors.borderStrong
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(todayAt * size.width, 3),
      Offset(todayAt * size.width, size.height - 3),
      Paint()
        ..color = EColors.accentGlow
        ..strokeWidth = 1.5,
    );
    for (final fraction in doneAt) {
      canvas.drawCircle(
        Offset(fraction * size.width, middle),
        _dotRadius,
        Paint()..color = EColors.success,
      );
    }
    if (dueAt == null) return;
    final center = Offset(dueAt! * size.width, middle);
    canvas.drawCircle(center, _dotRadius, Paint()..color = EColors.surface);
    canvas.drawCircle(
      center,
      _dotRadius,
      Paint()
        ..color = EColors.warning
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_LanePainter oldPainter) => true;
}
