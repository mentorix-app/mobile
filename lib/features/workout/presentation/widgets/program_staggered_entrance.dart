import 'dart:async';

import 'package:flutter/material.dart';

/// Появление карточки чуть позже предыдущей: подъём на 8 % высоты и проявление
/// (подход `AppStaggeredEntrance` из addicted_gym). [index] задаёт задержку;
/// после шестой карточки она не растёт. Играет один раз — прокрутка обратно не
/// повторяет. Если в системе отключена анимация — карточка сразу на месте.
class ProgramStaggeredEntrance extends StatefulWidget {
  const ProgramStaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  static const step = Duration(milliseconds: 60);
  static const maxSteps = 6;

  final int index;
  final Widget child;

  @override
  State<ProgramStaggeredEntrance> createState() =>
      _ProgramStaggeredEntranceState();
}

class _ProgramStaggeredEntranceState extends State<ProgramStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _offset = Tween(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  ).animate(_curve);
  Timer? _delay;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final steps = widget.index.clamp(0, ProgramStaggeredEntrance.maxSteps);
    _delay = Timer(ProgramStaggeredEntrance.step * steps, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(position: _offset, child: widget.child),
  );
}
