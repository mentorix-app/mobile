import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Метка «🏆 Арена» у следующего дня, в котором есть комплекс Арены.
class ArenaChip extends StatelessWidget {
  const ArenaChip({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.themeExt.brand;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: brand.success.withValues(alpha: AppOpacity.soft),
        borderRadius: BorderRadius.circular(AppRadii.component),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          l10n.trainersArenaChip,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: brand.successText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
