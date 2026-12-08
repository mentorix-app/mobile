import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/timer_format.dart';
import 'package:mentorix_app/features/timer/presentation/timer_texts.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_ring.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Кольцо с крупными цифрами. Тикает само (свой `Timer.periodic` и
/// `ValueNotifier`), а не через `build` экрана: время каждый тик заново
/// считается кубитом от момента старта, поэтому после фона цифры верные сразу.
/// Подход — `WorkoutElapsedTimer` из Addicted Gym.
class TimerDial extends StatefulWidget {
  const TimerDial({super.key});

  static const maxSize = 300.0;
  static const _tick = Duration(milliseconds: 100);

  @override
  State<TimerDial> createState() => _TimerDialState();
}

class _TimerDialState extends State<TimerDial> {
  late final TimerCubit _cubit = context.read<TimerCubit>();
  late final ValueNotifier<TimerSnapshot> _snapshot = ValueNotifier(
    _cubit.snapshotNow(),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      TimerDial._tick,
      (_) => _snapshot.value = _cubit.snapshotNow(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, TimerDial.maxSize);
        return ValueListenableBuilder<TimerSnapshot>(
          valueListenable: _snapshot,
          builder: (context, snapshot, _) {
            final config = _cubit.state.config;
            final countsUp =
                config.mode.countsUp && snapshot.phase != TimerPhase.countdown;
            final digits = formatTimerMs(snapshot.displayMs, roundUp: !countsUp);
            final label = timerPhaseLabel(l10n, config, snapshot);
            final detail = timerPhaseDetail(l10n, config, snapshot);
            return Center(
              child: TimerRing(
                size: size,
                progress: snapshot.progress,
                child: Semantics(
                  container: true,
                  label: [label, digits, detail].where((s) => s.isNotEmpty).join(', '),
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: ext.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Цифры растягиваются по ширине кольца: отдельного
                      // токена размера нет, крупный шрифт раскладку не ломает.
                      FittedBox(
                        child: Text(
                          digits,
                          maxLines: 1,
                          style: textTheme.displaySmall?.copyWith(
                            color: ext.foreground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (detail.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: ext.mutedForeground,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
