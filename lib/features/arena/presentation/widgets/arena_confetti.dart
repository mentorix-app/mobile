import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/arena_motion.dart';

/// Конфетти для топ-3 (S-18): один залп цветами бренда и медалей. При
/// «Уменьшить движение» не рисуется.
class ArenaConfetti extends StatefulWidget {
  const ArenaConfetti({super.key});

  @override
  State<ArenaConfetti> createState() => _ArenaConfettiState();
}

class _ArenaConfettiState extends State<ArenaConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  final _pieces = List.generate(60, (i) => _Piece(math.Random(i * 7919)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!ArenaMotion.reduced(context) && !_controller.isAnimating) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ArenaMotion.reduced(context)) return const SizedBox.shrink();
    final brand = context.themeExt.brand;
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(_controller, _pieces, [
          brand.sky,
          brand.success,
          brand.medalGold,
          brand.medalSilver,
          brand.medalBronze,
        ]),
      ),
    );
  }
}

class _Piece {
  _Piece(math.Random r)
    : x = r.nextDouble(),
      speed = 0.6 + r.nextDouble() * 0.6,
      drift = (r.nextDouble() - 0.5) * 0.3,
      spin = r.nextDouble() * math.pi * 4,
      delay = r.nextDouble() * 0.25,
      colorIndex = r.nextInt(5);

  final double x;
  final double speed;
  final double drift;
  final double spin;
  final double delay;
  /// Индекс в цветах конфетти painter'а (токены темы).
  final int colorIndex;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.pieces, this.colors)
    : super(repaint: animation);

  final Animation<double> animation;
  final List<_Piece> pieces;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t == 0 || t == 1) return;
    final paint = Paint();
    for (final p in pieces) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final dx = (p.x + p.drift * local) * size.width;
      final dy = -20 + local * p.speed * size.height;
      paint.color = colors[p.colorIndex % colors.length].withValues(alpha: 1 - local * local);
      canvas
        ..save()
        ..translate(dx, dy)
        ..rotate(p.spin * local)
        ..drawRect(const Rect.fromLTWH(-4, -2, 8, 4), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
