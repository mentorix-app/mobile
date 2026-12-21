import 'package:mentorix_app/features/app_config/presentation/stickers_enabled.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/presentation/calendar_navigation.dart';
import 'package:mentorix_app/features/calendar/presentation/completions_failure_message.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/completion_card.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_sticker_block.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_editor_sheet.dart';
import 'package:mentorix_app/features/today/presentation/widgets/today_block_error.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Содержимое дня: сверху мой стикер, ниже «Тренировка · видит тренер» с
/// отметками (MOB-6.4). Одно и то же в листе S-32 и под календарём S-19.
class DayDetails extends StatelessWidget {
  const DayDetails({
    super.key,
    required this.date,
    required this.status,
    required this.completions,
    required this.stickerStatus,
    required this.sticker,
    this.failure,
    this.onRetry,
    this.onOpenDay,
    this.closeSheetAfterSticker = false,
  });

  final DateTime date;
  final LoadStatus status;
  final List<DayCompletion> completions;
  final CompletionsFailure? failure;
  final LoadStatus stickerStatus;
  final DaySticker? sticker;
  final VoidCallback? onRetry;

  /// «Открыть день»; по умолчанию — переход во вкладку «Тренировки». Лист
  /// передаёт свой: сначала закрыться.
  final ValueChanged<DayCompletion>? onOpenDay;

  /// Лист дня: после сохранения или удаления стикера закрывается и он, чтобы
  /// не оставалась вторая шторка с тем же стикером.
  final bool closeSheetAfterSticker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.themeExt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stickersEnabled(context)) ...[
          DayStickerBlock(
            status: stickerStatus,
            sticker: sticker,
            onEdit: () async {
              final changed = await showStickerEditor(
                context,
                date: date,
                existing: sticker,
              );
              if (changed && closeSheetAfterSticker && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        Text(
          l10n.calendarSheetWorkouts,
          style: textTheme.labelMedium?.copyWith(color: tokens.mutedForeground),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (status == LoadStatus.loading && completions.isEmpty)
          const SkeletonBox(height: AppDimens.skeletonCardLg, radius: AppRadii.component)
        else if (status == LoadStatus.failure && failure != null)
          TodayBlockError(message: failure!.message(l10n), onRetry: onRetry)
        else if (completions.isEmpty)
          Text(
            l10n.calendarSheetNoWorkouts,
            style: textTheme.bodyMedium?.copyWith(color: tokens.mutedForeground),
          )
        else
          for (final completion in completions)
            Padding(
              key: ValueKey(completion.completionId),
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: CompletionCard(
                completion: completion,
                onOpenDay: () => onOpenDay != null
                    ? onOpenDay!(completion)
                    : CalendarNavigation.openDay(context, completion),
              ),
            ),
      ],
    );
  }
}
