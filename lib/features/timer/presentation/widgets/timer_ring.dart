import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Большое кольцо прогресса таймера: дорожка и дуга от 12 часов по часовой.
/// Подход — кольца активности Addicted Gym (`AppActivityRings`), цвета —
/// токены Mentorix: дуга `primary`, дорожка `muted`.
class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.progress,
    required this.size,
    this.strokeWidth = 14,
    this.child,
  });

  /// 0…1.
  final double progress;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _TimerRingPainter(
          progress: progress.clamp(0, 1).toDouble(),
          strokeWidth: strokeWidth,
          track: ext.muted,
          color: ext.primary,
        ),
        child: child == null
            ? null
            : Padding(
                padding: EdgeInsets.all(strokeWidth * 2),
                child: Center(child: child),
              ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  const _TimerRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.track,
    required this.color,
  });

  final double progress;
  final double strokeWidth;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - strokeWidth / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TimerRingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
