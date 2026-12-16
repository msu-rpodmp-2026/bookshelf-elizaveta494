import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/book.dart';

class ReadingDonutPainter extends CustomPainter {
  final Map<ReadingStatus, int> data;
  final Map<ReadingStatus, Color> colors;
  final double progress;
  final Color textColor;

  ReadingDonutPainter({
    required this.data,
    required this.colors,
    this.progress = 1.0,
    this.textColor = Colors.black87,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 16;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24;

    double startAngle = -math.pi / 2;

    data.forEach((status, value) {
      final sweep = (value / total) * 2 * math.pi * progress;
      paint.color = colors[status] ?? Colors.grey;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    });

    final textPainter = TextPainter(
      text: TextSpan(
        text: '$total',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textColor, // <-- цвет берётся из темы
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(ReadingDonutPainter old) =>
      old.data != data || old.progress != progress;
}

class ReadingDonut extends StatelessWidget {
  final Map<ReadingStatus, int> data;
  final Map<ReadingStatus, Color> colors;

  const ReadingDonut({super.key, required this.data, required this.colors});

  @override
  Widget build(BuildContext context) {
    if (data.values.fold<int>(0, (a, b) => a + b) == 0) {
      return const Center(child: Text('Каталог пуст'));
    }
    return SizedBox(
      width: 200,
      height: 200,
      child: CustomPaint(
        painter: ReadingDonutPainter(
          data: data,
          colors: colors,
          textColor: Theme.of(context)
              .colorScheme
              .onSurface, // <-- передаём цвет из темы
        ),
      ),
    );
  }
}
