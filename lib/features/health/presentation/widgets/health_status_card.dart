import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-28: подключено и когда дни последний раз дошли до сервера.
class HealthStatusCard extends StatelessWidget {
  const HealthStatusCard({super.key, required this.state});

  final HealthState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final last = state.lastSyncAt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.destructive.withValues(alpha: AppOpacity.soft),
                borderRadius: BorderRadius.circular(AppRadii.component),
              ),
              child: SizedBox.square(
                dimension: AppDimens.iconSpinner,
                child: Icon(
                  Icons.favorite_rounded,
                  size: AppDimens.iconLg,
                  color: tokens.destructive,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.healthStatusConnected, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    state.syncing
                        ? l10n.healthSyncing
                        : state.syncFailed
                        ? l10n.healthSyncFailed
                        : last == null
                        ? l10n.healthSyncNever
                        : l10n.healthSyncedAt(
                            DateFormat.MMMd(
                              l10n.localeName,
                            ).add_Hm().format(last),
                          ),
                    style: textTheme.bodySmall?.copyWith(
                      color: state.syncFailed && !state.syncing
                          ? tokens.destructive
                          : tokens.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
