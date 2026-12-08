import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/leaderboard_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/rank_reveal_screen.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_state.dart';

/// Вкладка «Арена» (S-15) с рейтингом комплекса (S-16) внутри вкладки.
/// Переход в день программы — в другую вкладку, поэтому `context.go`.
GoRoute arenaTabRoute() => GoRoute(
  path: RouteNames.arena,
  builder: (context, state) =>
      BlocSelector<TrainersCubit, TrainersState, bool>(
        // Пока список тренеров не загружен, пустое состояние «Нет тренера» не
        // показываем: решает только загруженный пустой список.
        selector: (state) => switch (state) {
          TrainersLoaded(:final trainers) => trainers.isNotEmpty,
          _ => true,
        },
        builder: (context, hasTrainer) => ArenaTab(
          hasTrainer: hasTrainer,
          onOpenLeaderboard: (id) =>
              context.push(RouteNames.arenaLeaderboardPath(id)),
          onOpenDay: (day) => _openDay(context, day),
        ),
      ),
  routes: [
    GoRoute(
      path: ':leaderboardId',
      builder: (context, state) => LeaderboardPage(
        leaderboardId: state.pathParameters['leaderboardId']!,
        onOpenDay: (day) => _openDay(context, day),
      ),
    ),
  ],
);

/// Раскрытие места (S-18) поверх оболочки. `extra` не переживает
/// восстановление экрана системой: без [ArenaRevealArgs] — рейтинг.
GoRoute arenaRevealRoute() => GoRoute(
  path: RouteNames.arenaReveal,
  redirect: (context, state) => state.extra is ArenaRevealArgs
      ? null
      : RouteNames.arenaLeaderboardPath(state.pathParameters['leaderboardId']!),
  builder: (context, state) {
    final leaderboardId = state.pathParameters['leaderboardId']!;

    return RankRevealScreen(
      args: state.extra! as ArenaRevealArgs,
      onOpenLeaderboard: () =>
          context.go(RouteNames.arenaLeaderboardPath(leaderboardId)),
      onDone: () => context.canPop()
          ? context.pop()
          : context.go(RouteNames.arenaLeaderboardPath(leaderboardId)),
    );
  },
);

void _openDay(BuildContext context, ArenaProgramDay day) =>
    context.go(RouteNames.workoutDayPath(day.trainerId, day.dayKey));
