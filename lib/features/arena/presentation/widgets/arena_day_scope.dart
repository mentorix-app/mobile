import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_state.dart';

/// Рейтинг комплекса для карточки дня. Перечитали программу (pull-to-refresh,
/// возврат в приложение) — перечитывается и он.
class ArenaDayScope extends StatelessWidget {
  const ArenaDayScope({
    super.key,
    required this.leaderboardId,
    required this.child,
  });

  final String leaderboardId;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(leaderboardId),
    create: (_) => GetIt.I<ArenaDayCubit>(param1: leaderboardId)..load(),
    child: BlocListener<ProgramCubit, ProgramState>(
      listenWhen: (previous, state) =>
          previous is ProgramLoaded &&
          state is ProgramLoaded &&
          !identical(previous.data, state.data),
      listener: (context, _) => context.read<ArenaDayCubit>().load(),
      child: child,
    ),
  );
}
