import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:mentorix_app/features/health/presentation/health_failure_message.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_connect_card.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_stats_cards.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_visibility_card.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Сегмент «Здоровье» вкладки «Прогресс» (S-21): история с сервера. Дошла
/// синхронизация — данные перечитываются.
class HealthProgressView extends StatelessWidget {
  const HealthProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = context.read<HealthStatsCubit>();
    const gap = SizedBox(height: AppSpacing.md);

    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (a, b) =>
          a.lastSyncAt != b.lastSyncAt || a.connected != b.connected,
      listener: (context, _) => stats.load(),
      buildWhen: (a, b) =>
          a.connected != b.connected || a.stepsGoal != b.stepsGoal,
      builder: (context, health) =>
          BlocBuilder<HealthStatsCubit, HealthStatsState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!health.connected) ...[
                  HealthConnectCard(
                    onTap: () => context.push(RouteNames.profileHealth),
                  ),
                  gap,
                ],
                AppSegmentedControl<HealthPeriod>(
                  options: [
                    (l10n.healthPeriodWeek, HealthPeriod.week),
                    (l10n.healthPeriodMonth, HealthPeriod.month),
                  ],
                  selected: state.period,
                  onSelected: stats.select,
                ),
                gap,
                switch (state) {
                  HealthStatsLoading() => const Column(
                    children: [
                      SkeletonBox(height: AppDimens.skeletonHero),
                      gap,
                      SkeletonBox(height: AppDimens.skeletonHero),
                    ],
                  ),
                  HealthStatsFailed(:final failure) => EmptyState(
                    icon: Icons.error_outline,
                    title: failure.message(l10n),
                    actionLabel: l10n.retryAction,
                    onAction: stats.load,
                  ),
                  HealthStatsLoaded(stats: final data) when data.isEmpty =>
                    EmptyState(
                      icon: Icons.monitor_heart_outlined,
                      title: l10n.healthEmptyTitle,
                      body: health.connected ? l10n.healthEmptyBody : null,
                    ),
                  HealthStatsLoaded(stats: final data) => HealthStatsCards(
                    stats: data,
                    stepsGoal: health.stepsGoal,
                  ),
                },
                gap,
                HealthVisibilityCard(
                  onChange: () => context.push(RouteNames.profileSharing),
                ),
              ],
            ),
          ),
    );
  }
}
