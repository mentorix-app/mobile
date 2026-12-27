import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/presentation/health_platform.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Подключить Apple Health / Health Connect»: на «Сегодня» и в «Прогрессе»,
/// пока Health не подключён. Ведёт на S-28.
class HealthConnectCard extends StatelessWidget {
  const HealthConnectCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(Icons.favorite_outline, color: tokens.destructive),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.healthOfferTitle(HealthPlatform.name(context, l10n)),
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.todayHealthBody,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: AppDimens.iconLg,
                  color: tokens.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
