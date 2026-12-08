import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/calendar_month_view.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/progress_trainer_links.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Корень вкладки «Прогресс» (S-19, сегмент «Тренировки»): сверху переход к
/// статистике каждого тренера, ниже календарь месяца с отметками и стикерами,
/// под ним — выбранный день. Сегмент «Здоровье» (S-21) появится с F5.
class ProgressCalendarScreen extends StatelessWidget {
  const ProgressCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final calendar = context.read<CalendarMonthCubit>();
    final trainers = context.read<TrainersCubit>();

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: AdaptiveRefreshScrollView(
          onRefresh: () => Future.wait([calendar.refresh(), trainers.refresh()]),
          headerSlivers: [LargeTitleSliverAppBar(title: l10n.navProgress)],
          slivers: const [
            ProgressTrainerLinks(),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: CalendarMonthView(),
            ),
            SliverBottomBarInset(),
          ],
        ),
      ),
    );
  }
}
