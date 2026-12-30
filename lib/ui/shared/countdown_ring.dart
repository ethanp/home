import 'dart:math' as math;

import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/todo.dart';

/// How much of a repeating todo's interval is left: full just after it was
/// done, empty once it is due. The large ring counts the days inside.
class const CountdownRing({
  super.key,
  required final Todo todo,
  required final CalendarDay today,
  final double diameter = 76,
  final bool showsDays = true,
}) extends StatelessWidget {
  Color get _color => todo.isDueSoon(today) ? EColors.warning : EColors.success;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: diameter,
    child: CustomPaint(
      painter: _RingPainter(
        fraction: todo.remainingFraction(today),
        color: _color,
        strokeWidth: math.max(3, diameter * 0.08),
      ),
      child: showsDays ? Center(child: _days()) : null,
    ),
  );

  Widget _days() {
    final int daysLeft = todo.dueOn!.daysSince(today);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${daysLeft.abs()}',
              style: EText.headline.small.withColor(_color).copyWith(height: 1),
            ),
            Text(
              daysLeft < 0
                  ? 'days late'
                  : daysLeft == 1
                  ? 'day'
                  : 'days',
              style: EText.label.small.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter({
  required final double fraction,
  required final Color color,
  required final double strokeWidth,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect circle = (Offset.zero & size).deflate(strokeWidth / 2);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawOval(circle, stroke..color = color.withValues(alpha: 0.2));
    if (fraction <= 0) return;
    canvas.drawArc(
      circle,
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      stroke..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldPainter) =>
      fraction != oldPainter.fraction ||
      color != oldPainter.color ||
      strokeWidth != oldPainter.strokeWidth;
}
