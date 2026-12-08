import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/presentation/completion_time_format.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Верх выполненного дня (S-11 «выполнено»): «✓ Выполнено» цветом lime и время
/// отметки (`completed_at`, BE-10.2; не пришло — без времени), рамка lime.
/// [details] — текст результата и ответ тренера (`DayCompletionDetails`), если
/// их подключили; в ответе программы их нет.
class CompletedDayCard extends StatelessWidget {
  const CompletedDayCard({super.key, this.completedAt, this.details});

  final DateTime? completedAt;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = context.themeExt.brand;
    final textTheme = Theme.of(context).textTheme;
    final at = completedAt;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius:
            (Theme.of(context).cardTheme.shape as RoundedRectangleBorder?)?.borderRadius ??
            BorderRadius.zero,
        side: BorderSide(color: palette.success.withValues(alpha: AppOpacity.strong)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, size: AppDimens.iconLg, color: palette.successText),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.dayCompleted,
                    style: textTheme.titleMedium?.copyWith(color: palette.successText),
                  ),
                ),
                if (at != null)
                  Text(
                    formatCompletionTime(at, l10n.localeName),
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedForeground,
                    ),
                  ),
              ],
            ),
            if (details != null) ...[
              const SizedBox(height: AppSpacing.md),
              details!,
            ],
          ],
        ),
      ),
    );
  }
}
