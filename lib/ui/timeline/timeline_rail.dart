import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A timeline row: its stretch of the line with a dot, then [child]. The line
/// is dashed and the dot hollow in the future.
class const TimelineRail({
  super.key,
  required final Color dotColor,
  required final Widget child,
  final bool isFuture = false,
  final bool isEmphasized = false,

  /// True for the topmost row, whose line starts at its dot.
  final bool startsLine = false,
  final bool endsLine = false,
}) extends StatelessWidget {
  static const _railWidth = 22.0;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RailPainter(this),
    child: Padding(
      padding: const EdgeInsets.only(left: _railWidth),
      child: child,
    ),
  );
}

class _RailPainter(final TimelineRail rail) extends CustomPainter {
  static const _lineX = 7.0;
  static const _dash = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final double dotY = size.height / 2;
    final double radius = rail.isEmphasized ? 6 : 4.5;
    if (!rail.startsLine) {
      _line(canvas, 0, dotY - radius, isDashed: rail.isFuture || _isToday);
    }
    if (!rail.endsLine) {
      _line(canvas, dotY + radius, size.height, isDashed: rail.isFuture);
    }
    canvas.drawCircle(
      Offset(_lineX, dotY),
      radius,
      Paint()
        ..color = rail.dotColor
        ..style = rail.isFuture ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 2,
    );
  }

  /// Above today's dot the line still belongs to the future.
  bool get _isToday => rail.isEmphasized;

  void _line(
    Canvas canvas,
    double top,
    double bottom, {
    required bool isDashed,
  }) {
    final paint = Paint()
      ..color = EColors.borderStrong
      ..strokeWidth = 1.5;
    if (!isDashed) {
      canvas.drawLine(Offset(_lineX, top), Offset(_lineX, bottom), paint);
      return;
    }
    for (var dashTop = top; dashTop < bottom; dashTop += _dash * 2) {
      canvas.drawLine(
        Offset(_lineX, dashTop),
        Offset(_lineX, (dashTop + _dash).clamp(top, bottom)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RailPainter oldPainter) =>
      rail.dotColor != oldPainter.rail.dotColor ||
      rail.isFuture != oldPainter.rail.isFuture ||
      rail.startsLine != oldPainter.rail.startsLine ||
      rail.endsLine != oldPainter.rail.endsLine;
}
