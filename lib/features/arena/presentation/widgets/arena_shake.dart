import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mentorix_app/features/arena/presentation/arena_motion.dart';

/// Встряхивает поле, когда под ним появляется ошибка. Подход перенесён из
/// `AppShake` Addicted Gym. При «Уменьшить движение» — неподвижно.
///
/// TODO(arena): заменить общим виджетом в `lib/core/widgets`, когда он появится.
class ArenaShake extends StatefulWidget {
  const ArenaShake({super.key, required this.error, required this.child});

  final String? error;
  final Widget child;

  @override
  State<ArenaShake> createState() => _ArenaShakeState();
}

class _ArenaShakeState extends State<ArenaShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(ArenaShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    final appeared = oldWidget.error == null && widget.error != null;
    if (appeared && !ArenaMotion.reduced(context)) {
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
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 6) * 8 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
