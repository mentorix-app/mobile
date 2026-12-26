import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';

/// Столбцы по дням и пунктир цели. `null` — данных нет, столбца нет.
class HealthBarsPainter extends CustomPainter {
  const HealthBarsPainter({
    required this.values,
    required this.color,
    required this.goalColor,
    this.goal,
  });

  final List<int?> values;
  final Color color;
  final Color goalColor;
  final int? goal;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final top = values.fold<int>(
      math.max(goal ?? 0, 1),
      (best, value) => math.max(best, value ?? 0),
    );
    double heightOf(int value) => size.height * value / top;

    final slot = size.width / values.length;
    final width = math.min(slot * 0.7, AppDimens.healthBarMaxWidth);
    final radius = Radius.circular(width / 4);
    final bar = Paint()..color = color;
    for (final (index, value) in values.indexed) {
      if (value == null) continue;
      final height = math.max(heightOf(value), AppDimens.healthBarMinHeight);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            slot * index + (slot - width) / 2,
            size.height - height,
            width,
            height,
          ),
          topLeft: radius,
          topRight: radius,
        ),
        bar,
      );
    }

    if (goal case final goal?) {
      final y = size.height - heightOf(goal);
      final line = Paint()
        ..color = goalColor
        ..strokeWidth = AppDimens.borderEmphasis;
      for (var x = 0.0; x < size.width; x += AppDimens.healthGoalDash * 2) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + AppDimens.healthGoalDash, size.width), y),
          line,
        );
      }
    }
  }

  @override
  bool shouldRepaint(HealthBarsPainter old) =>
      old.values != values ||
      old.color != color ||
      old.goalColor != goalColor ||
      old.goal != goal;
}
