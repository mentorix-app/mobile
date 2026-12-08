import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Ошибка одного блока: текст и «Повторить». Остальные блоки экрана живут
/// своей жизнью (MOB-7.2).
class TodayBlockError extends StatelessWidget {
  const TodayBlockError({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.themeExt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.mutedForeground,
                ),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(width: AppSpacing.md),
              GlassButton.custom(
                onTap: onRetry!,
                label: l10n.retryAction,
                height: 40,
                shape: const LiquidRoundedSuperellipse(borderRadius: 20),
                useOwnLayer: true,
                quality: GlassQuality.premium,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      l10n.retryAction,
                      style: textTheme.labelLarge?.copyWith(
                        color: tokens.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
