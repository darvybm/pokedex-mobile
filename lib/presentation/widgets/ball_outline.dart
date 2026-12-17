import 'package:flutter/material.dart';

/// A Poké Ball drawn as a thin outline, used as background decoration.
class BallOutline extends StatelessWidget {
  const BallOutline({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _BallOutlinePainter(color)),
    );
  }
}

class _BallOutlinePainter extends CustomPainter {
  const _BallOutlinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final stroke = r * 0.09;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas
      ..drawCircle(center, r - stroke / 2, paint)
      ..drawLine(Offset(center.dx - r, center.dy), Offset(center.dx - r * 0.3, center.dy), paint)
      ..drawLine(Offset(center.dx + r * 0.3, center.dy), Offset(center.dx + r, center.dy), paint)
      ..drawCircle(center, r * 0.3 - stroke / 2, paint)
      ..drawCircle(center, r * 0.13, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BallOutlinePainter old) => old.color != color;
}
