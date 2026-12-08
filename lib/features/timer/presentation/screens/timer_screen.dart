import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_view.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

/// S-13 «Таймер» для блока дня (F2). Точка входа фичи: создаёт [TimerCubit]
/// (как `builder` маршрута) и показывает [TimerView].
///
/// [config] — режим не по типу блока (по умолчанию `TimerConfig.fromBlock`).
/// [onFinished] получает итог по «Записать результат»; навигацию дальше
/// (S-17, черновик S-14) решает вызывающий.
class TimerScreen extends StatelessWidget {
  const TimerScreen({
    super.key,
    required this.block,
    this.config,
    this.onFinished,
  });

  final ProgramBlock block;
  final TimerConfig? config;
  final ValueChanged<TimerResult>? onFinished;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimerCubit>(
      create: (_) =>
          GetIt.I<TimerCubit>(param1: config ?? TimerConfig.fromBlock(block))..init(),
      child: TimerView(block: block, onFinished: onFinished),
    );
  }
}
