import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/analytics_cubit.dart';

/// `AnalyticsCubit` тренера для экрана статистики. Ключ по `trainerId` не даёт
/// переиспользовать кубит другого тренера, когда вкладка «Прогресс» переключается
/// между ними.
class StatsScope extends StatelessWidget {
  const StatsScope({super.key, required this.trainerId, required this.child});

  final String trainerId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AnalyticsCubit>(
      key: ValueKey(trainerId),
      create: (_) => GetIt.I<AnalyticsCubit>(param1: trainerId)..load(),
      child: BlocListener<ClientActivityCubit, int>(
        listener: (context, _) =>
            context.read<AnalyticsCubit>().refresh(silent: true),
        child: child,
      ),
    );
  }
}
