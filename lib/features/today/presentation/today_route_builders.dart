import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/reminders/presentation/screens/notifications_screen.dart';
import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/presentation/cubit/arena_changes_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/today/presentation/screens/today_screen.dart';

/// Готовые `builder` маршрутов для роутера (CLAUDE.md, 4: кубиты фич — на уровне
/// роута). Подключает ветка shell:
///
/// ```dart
/// GoRoute(path: '/', builder: (c, s) => TodayRouteBuilders.today())
/// ```
abstract final class TodayRouteBuilders {
  /// S-08, корень вкладки «Сегодня».
  static Widget today({
    ValueChanged<ArenaChange>? onOpenArena,
    bool showHealth = false,
  }) =>
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => GetIt.I<WeekStripCubit>()..load()),
          BlocProvider(create: (_) => GetIt.I<NextWorkoutCubit>()..load()),
          BlocProvider(
            create: (_) {
              final cubit = GetIt.I<ArenaChangesCubit>();
              if (onOpenArena != null) cubit.load();
              return cubit;
            },
          ),
          BlocProvider(create: (_) => GetIt.I<LastReplyCubit>()..load()),
        ],
        // День отмечен, результат внесён или вернулись в приложение: блоки
        // перечитываются тихо, показанное остаётся до ответа.
        child: BlocListener<ClientActivityCubit, int>(
          listener: (context, _) {
            context.read<WeekStripCubit>().refresh(silent: true);
            context.read<NextWorkoutCubit>().load(silent: true);
            context.read<LastReplyCubit>().load(force: true, silent: true);
            if (onOpenArena != null) context.read<ArenaChangesCubit>().load();
          },
          child: TodayScreen(onOpenArena: onOpenArena, showHealth: showHealth),
        ),
      );

  /// Кубит календаря для сегмента «Тренировки» вкладки «Прогресс» (S-19):
  /// [child] содержит `CalendarMonthView` (сливер). Без [child] — отдельный
  /// `CalendarScreen`.
  static Widget calendar({Widget child = const CalendarScreen()}) =>
      BlocProvider(
        create: (_) => GetIt.I<CalendarMonthCubit>()..load(),
        child: BlocListener<ClientActivityCubit, int>(
          listener: (context, _) =>
              context.read<CalendarMonthCubit>().refresh(silent: true),
          child: child,
        ),
      );

  /// S-27 «Уведомления» (`/profile/notifications`). Telegram — из сессии.
  static Widget notifications(BuildContext context) {
    final session = context.read<SessionCubit>().state;
    final telegramLinked =
        session is SessionAuthenticated && session.profile.telegramLinked;
    return BlocProvider(
      create: (_) =>
          GetIt.I<NotificationSettingsCubit>(param1: telegramLinked)..load(),
      child: const NotificationsScreen(),
    );
  }
}
