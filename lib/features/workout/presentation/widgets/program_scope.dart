import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';

/// `ProgramCubit` экрана программы — или дня, открытого не из неё. Экраны поверх
/// (день, отметка) получают этот же кубит через `extra`. Ключ по `trainerId` не
/// даёт переиспользовать кубит другого тренера.
class ProgramScope extends StatelessWidget {
  const ProgramScope({
    super.key,
    required this.trainerId,
    required this.child,
  });

  final String trainerId;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProgramCubit>(
      key: ValueKey(trainerId),
      create: (_) => GetIt.I<ProgramCubit>(param1: trainerId)..load(),
      child: BlocListener<ClientActivityCubit, int>(
        listener: (context, _) =>
            context.read<ProgramCubit>().refresh(silent: true),
        child: child,
      ),
    );
  }
}
