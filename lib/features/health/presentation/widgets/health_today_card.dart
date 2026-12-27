import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/health/domain/entities/health_goals.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/features/health/presentation/health_format.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_connect_card.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_ring.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Health на «Сегодня» (MOB-5.3): кольца шагов, активных калорий и сна прямо с
/// телефона. Не подключено — предложение подключить.
class HealthTodayCard extends StatelessWidget {
  const HealthTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.themeExt.brand;

    return BlocBuilder<HealthCubit, HealthState>(
      buildWhen: (a, b) =>
          a.connected != b.connected ||
          a.today != b.today ||
          a.todayFailed != b.todayFailed ||
          a.stepsGoal != b.stepsGoal,
      builder: (context, state) {
        if (!state.connected) {
          return HealthConnectCard(
            onTap: () => context.push(RouteNames.profileHealth),
          );
        }
        final day = state.today;
        if (day == null && !state.todayFailed) {
          return const SkeletonBox(height: AppDimens.skeletonHealthToday);
        }
        double? progress(int? value, int goal) =>
            value == null ? null : value / goal;

        return Card(
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => context.go(RouteNames.progressHealth),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: HealthRing(
                        icon: Icons.directions_walk_rounded,
                        color: brand.success,
                        value: HealthFormat.number(l10n, day?.steps),
                        label: l10n.healthMetricSteps,
                        progress: progress(day?.steps, state.stepsGoal),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: HealthRing(
                        icon: Icons.local_fire_department_outlined,
                        color: brand.sky,
                        value: HealthFormat.energy(l10n, day?.activeEnergyKcal),
                        label: l10n.healthTodayEnergy,
                        progress: progress(
                          day?.activeEnergyKcal,
                          HealthGoals.activeEnergyKcal,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: HealthRing(
                        icon: Icons.bedtime_outlined,
                        color: brand.skyDeep,
                        value: HealthFormat.sleep(l10n, day?.sleepMinutes),
                        label: l10n.healthMetricSleep,
                        progress: progress(
                          day?.sleepMinutes,
                          HealthGoals.sleepMinutes,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
