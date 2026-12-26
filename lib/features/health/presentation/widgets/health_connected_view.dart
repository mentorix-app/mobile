import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:mentorix_app/features/health/presentation/health_format.dart';
import 'package:mentorix_app/features/health/presentation/health_platform.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_metrics_list.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_status_card.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-28, Health подключён: статус, что читаем, доступ тренеров и цель шагов.
class HealthConnectedView extends StatelessWidget {
  const HealthConnectedView({
    super.key,
    required this.state,
    required this.onSharing,
    required this.onGoal,
  });

  final HealthState state;
  final VoidCallback onSharing;
  final VoidCallback onGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: context.themeExt.mutedForeground,
    );
    final stats = context.watch<HealthStatsCubit>().state;
    final sharing = context.watch<HealthSharingCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthStatusCard(state: state),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.healthReadLabel, style: muted),
        HealthMetricsList(
          stats: stats is HealthStatsLoaded ? stats.stats : null,
        ),
        Text(
          HealthPlatform.isIos(context)
              ? l10n.healthPermissionsHintIos
              : l10n.healthPermissionsHintAndroid,
          style: muted,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppMenuGroup(
          children: [
            AppMenuItem(
              icon: Icons.shield_outlined,
              label: l10n.healthSharingRow,
              value: sharing is HealthSharingLoaded
                  ? l10n.healthSharingCount(
                      sharing.trainers.where((t) => t.sharesHealth).length,
                      sharing.trainers.length,
                    )
                  : null,
              onTap: onSharing,
              showChevron: false,
            ),
            AppMenuItem(
              icon: Icons.flag_outlined,
              label: l10n.healthGoalTitle,
              value: HealthFormat.number(l10n, state.stepsGoal),
              onTap: onGoal,
              showChevron: false,
            ),
          ],
        ),
      ],
    );
  }
}
