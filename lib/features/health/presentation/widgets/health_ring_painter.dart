import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Кольцо цели: дорожка и дуга от 12 часов по часовой.
class HealthRingPainter extends CustomPainter {
  const HealthRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.track,
    required this.color,
  });

  /// 0…1.
  final double progress;
  final double strokeWidth;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(HealthRingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
