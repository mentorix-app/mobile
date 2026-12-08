import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/snack_bar_bottom_inset.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_complete_bar.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_view.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/rest_day_view.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Найденный день: тренировка ([DayView]) или день отдыха ([RestDayView]).
///
/// «Отметить выполненной» есть, только когда день можно отметить (у назначения есть
/// все идентификаторы, у дня — ключ и упражнения) и он ещё не выполнен по
/// `completed_days` сервера. Панель — `Scaffold.bottomNavigationBar`: нижний отступ
/// экрана берёт на себя она.
class DayScreenBody extends StatelessWidget {
  const DayScreenBody({
    super.key,
    required this.trainerId,
    required this.dayKey,
    required this.located,
    required this.data,
    required this.onRefresh,
    this.actions = const DayScreenActions(),
  });

  final String trainerId;
  final String dayKey;
  final LocatedDay located;
  final TrainerProgram data;
  final Future<void> Function() onRefresh;

  /// Таймер, ввод результата Арены и статус комплекса — снаружи (S-11).
  final DayScreenActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = located.day;
    final title = day.isRest
        ? l10n.programDayRestTitle(day.dayNumber)
        : l10n.workoutDayTitle(located.weekNumber, day.dayNumber);
    final completed = data.isCompleted(day);
    final canComplete = !completed && data.completionTargetFor(dayKey) != null;

    return SnackBarBottomInset(
      // Без закреплённой кнопки уведомление встало бы под плавающую панель
      // (`Scaffold` дня тянется под неё): поднимаем его на высоту панели. С
      // кнопкой оно встаёт над ней само.
      inset: canComplete ? 0 : MediaQuery.paddingOf(context).bottom,
      child: Scaffold(
      body: SafeArea(
        top: false,
        // Нижний отступ даёт `DayView` (`SliverBottomBarInset`): прокрутка уходит
        // под панель. Закреплённая кнопка (`bottomNavigationBar`) сама снимает
        // отступ панели с тела и встаёт над стеклом.
        bottom: false,
        child: day.isRest
            ? RestDayView(
                title: title,
                trainerId: trainerId,
                day: day,
                trainerName: data.trainerName,
                next: const FindNextWorkoutDay()(data),
                onRefresh: onRefresh,
              )
            : DayView(
                title: title,
                trainerId: trainerId,
                located: located,
                data: data,
                actions: actions,
                onRefresh: onRefresh,
              ),
      ),
      // Закреплена внизу: тело кончается над ней, уведомления встают над ней.
      bottomNavigationBar: canComplete
          ? DayCompleteBar(
              // Экран отметки открывается поверх оболочки и берёт `ProgramCubit`
              // дня отсюда: ProgramScope остаётся под ним, на вкладке.
              onPressed: () => context.push(
                RouteNames.completeDayPath(trainerId, dayKey),
                extra: context.read<ProgramCubit>(),
              ),
            )
          : null,
      ),
    );
  }
}
