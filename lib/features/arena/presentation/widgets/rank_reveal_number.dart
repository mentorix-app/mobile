import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/features/arena/presentation/arena_motion.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_rolling_number.dart';

/// Крупное место «#3», которое прокатывается от прежнего места (или от
/// последнего) к новому и «приземляется» с хаптиком (S-18).
class RankRevealNumber extends StatefulWidget {
  const RankRevealNumber({
    super.key,
    required this.from,
    required this.to,
    required this.style,
    this.podium = false,
  });

  final int from;
  final int to;
  final TextStyle style;

  /// Топ-3 — сильный хаптик.
  final bool podium;

  @override
  State<RankRevealNumber> createState() => _RankRevealNumberState();
}

class _RankRevealNumberState extends State<RankRevealNumber> {
  late final _shown = ValueNotifier<int>(widget.from);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    final delay = ArenaMotion.reduced(context)
        ? Duration.zero
        : const Duration(milliseconds: 450);
    _timer = Timer(delay, () {
      _shown.value = widget.to;
      widget.podium ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _shown,
      builder: (context, rank, _) => ArenaRollingNumber('#$rank', style: widget.style),
    );
  }
}
