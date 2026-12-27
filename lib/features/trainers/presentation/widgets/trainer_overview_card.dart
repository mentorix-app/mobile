import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_user_avatar.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/presentation/widgets/trainer_program_progress.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Карточка тренера S-09: аватар, имя, программа; ниже — прогресс, «Далее» с 🏆
/// и «Последняя тренировка». Без программы — «Тренер ещё не назначил
/// программу». Сводки нет (старый бэкенд, ошибка) — только имя и переход.
class TrainerOverviewCard extends StatelessWidget {
  const TrainerOverviewCard({
    super.key,
    required this.trainer,
    this.summary,
    this.loading = false,
    this.onTap,
  });

  final LinkedTrainer trainer;
  final TrainerSummary? summary;

  /// Сводка ещё грузится: под именем скелетон.
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final name = trainer.trainerDisplayName.trim().isEmpty
        ? l10n.trainerDefaultName
        : trainer.trainerDisplayName.trim();
    final program = summary?.program;
    final noProgram = summary?.status == ProgramSummaryStatus.noProgram;

    final subtitle = switch ((program, noProgram)) {
      (final program?, _) => localizedName(
        name: program.name,
        nameRu: program.nameRu,
        localeName: l10n.localeName,
      ),
      (_, true) => l10n.trainersNoProgram,
      _ => null,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppUserAvatar(name: name, avatarUrl: trainer.avatarUrl ?? summary?.avatarUrl),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                          if (subtitle != null && subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: tokens.mutedForeground,
                              ),
                            )
                          else if (loading)
                            const Padding(
                              padding: EdgeInsets.only(top: AppSpacing.xs),
                              child: SkeletonBox(
                                height: AppDimens.skeletonLine,
                                width: AppDimens.skeletonWidthSm,
                                radius: AppRadii.sm,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (onTap != null)
                      Icon(Icons.chevron_right, color: tokens.mutedForeground),
                  ],
                ),
                if (program != null) TrainerProgramProgress(summary: program),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
