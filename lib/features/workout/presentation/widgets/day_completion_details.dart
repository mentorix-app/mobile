import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/completion_record.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/result_bubble.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_reply_bubble.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Содержимое карточки «Выполнено»: текст результата и ответ тренера или
/// «Тренер ещё не ответил — придёт уведомление» с жёлтой точкой (как «ждёт
/// ответа» в календаре, R-10.4).
class DayCompletionDetails extends StatelessWidget {
  const DayCompletionDetails({super.key, required this.record});

  /// Жёлтая точка «ждёт ответа» — `medal-gold` из раздела 5 спеки.
  /// TODO(shell): токен темы после слияния.
  static const awaitingDot = Color(0xFFFACC15);

  final CompletionRecord record;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (record.resultText.isNotEmpty) ResultBubble(text: record.resultText),
        for (final comment in record.comments) ...[
          const SizedBox(height: AppSpacing.sm),
          TrainerReplyBubble(key: ValueKey(comment.id), comment: comment),
        ],
        if (record.comments.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const ExcludeSemantics(
                child: SizedBox.square(
                  dimension: AppSpacing.sm,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: awaitingDot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).dayAwaitingTrainer,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
