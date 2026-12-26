import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_metrics_list.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Объяснение до системного запроса: зачем, что читаем и кто увидит. Общее для
/// онбординга S-06 и неподключённого S-28.
class HealthOffer extends StatelessWidget {
  const HealthOffer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.healthOfferBody, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        const HealthMetricsList(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.healthOfferPrivacy,
          style: textTheme.bodySmall?.copyWith(
            color: context.themeExt.mutedForeground,
          ),
        ),
      ],
    );
  }
}
