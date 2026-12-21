import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Заглушка «Подключить Apple Health / Health Connect» (F7, F5 ещё не сделан):
/// без действия, с меткой «Скоро».
class HealthConnectCard extends StatelessWidget {
  const HealthConnectCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;

    return Card(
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
                    isIos ? l10n.todayHealthTitleIos : l10n.todayHealthTitleAndroid,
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
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: tokens.muted,
                borderRadius: BorderRadius.circular(AppRadii.component),
              ),
              child: Text(
                l10n.todayHealthSoon,
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.mutedForeground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
