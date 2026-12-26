import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_notify_offer.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/presentation/leaderboard_refresh_request.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/leaderboard_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/rank_reveal_screen.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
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
        builder: (context, hasTrainer) => ArenaScreen(
          hasTrainer: hasTrainer,
          onOpenLeaderboard: (id) =>
              context.push(RouteNames.arenaLeaderboardPath(id)),
          onOpenDay: (day) => _openDay(context, day),
        ),
      ),
  routes: [
    GoRoute(
      path: ':leaderboardId',
      builder: (context, state) {
        final leaderboardId = state.pathParameters['leaderboardId']!;

        return LeaderboardPage(
          // Другой комплекс или новый запрос из push — рейтинг с начала.
          key: ValueKey<Object>(switch (state.extra) {
            final LeaderboardRefreshRequest request => request,
            _ => leaderboardId,
          }),
          leaderboardId: leaderboardId,
          onOpenDay: (day) => _openDay(context, day),
        );
      },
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
      notifyOffer: () => _notifyOffer(context),
      onEnableNotifications: (offer) async => switch (offer) {
        ArenaNotifyOffer.push =>
          await GetIt.I<PushPermissionPrompt>().askIfPossible(),
        ArenaNotifyOffer.telegram =>
          context.mounted
              ? await context.push(RouteNames.profileTelegram)
              : null,
      },
    );
  },
);

/// S-31: iOS — пока система ещё не спрашивала; Android (push нет) — пока не
/// привязан Telegram. Иначе предлагать нечего.
Future<ArenaNotifyOffer?> _notifyOffer(BuildContext context) async {
  final telegramLinked = switch (context.read<SessionCubit>().state) {
    SessionAuthenticated(:final profile) => profile.telegramLinked,
    _ => true,
  };
  if (GetIt.I.isRegistered<PushPermissionPrompt>()) {
    final canAsk = await GetIt.I<PushPermissionPrompt>().canAsk();
    return canAsk ? ArenaNotifyOffer.push : null;
  }
  return telegramLinked ? null : ArenaNotifyOffer.telegram;
}

void _openDay(BuildContext context, ArenaProgramDay day) =>
    context.go(RouteNames.workoutDayPath(day.trainerId, day.dayKey));
