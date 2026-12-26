import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/calendar_month_view.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/progress_trainer_links.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_progress_view.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/health_sharing_loader.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Корень вкладки «Прогресс» (S-19, сегмент «Тренировки»): сверху переход к
/// статистике каждого тренера, ниже календарь месяца с отметками и стикерами,
/// под ним — выбранный день. Сегмент «Здоровье» (S-21) — [health]; какой
/// открыт, хранит адрес, поэтому на него ведёт и карточка «Сегодня».
class ProgressCalendarScreen extends StatelessWidget {
  const ProgressCalendarScreen({
    super.key,
    this.showHealth = false,
    this.health = false,
  });

  /// Health включён флагами: виден переключатель сегментов.
  final bool showHealth;

  /// Открыт сегмент «Здоровье».
  final bool health;

  Future<void> _refresh(BuildContext context) => Future.wait(
    health
        ? [
            context.read<HealthCubit>().refresh(),
            context.read<HealthStatsCubit>().load(),
            context.read<HealthSharingCubit>().load(),
          ]
        : [
            context.read<CalendarMonthCubit>().refresh(),
            context.read<TrainersCubit>().refresh(),
          ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: AdaptiveRefreshScrollView(
          onRefresh: () => _refresh(context),
          headerSlivers: [LargeTitleSliverAppBar(title: l10n.navProgress)],
          slivers: [
            if (showHealth)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: AppSegmentedControl<bool>(
                    options: [
                      (l10n.healthSegmentWorkouts, false),
                      (l10n.healthSegmentHealth, true),
                    ],
                    selected: health,
                    onSelected: (value) => context.go(
                      value ? RouteNames.progressHealth : RouteNames.progress,
                    ),
                  ),
                ),
              ),
            if (health)
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverToBoxAdapter(
                  child: HealthSharingLoader(child: HealthProgressView()),
                ),
              )
            else ...[
              const ProgressTrainerLinks(),
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: CalendarMonthView(),
              ),
            ],
            const SliverBottomBarInset(),
          ],
        ),
      ),
    );
  }
}
