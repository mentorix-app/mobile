import 'package:flutter/material.dart';

/// Загнутый правый нижний угол большого стикера: треугольник цвета стикера,
/// затемнённого [shade] (чёрный с прозрачностью — без нового цвета).
class StickerFoldPainter extends CustomPainter {
  const StickerFoldPainter({required this.color, required this.shade});

  final Color color;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(path, Paint()..color = shade);
  }

  @override
  bool shouldRepaint(StickerFoldPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.shade != shade;
}
