import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/exercise_volume.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_video_preview.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_avatar.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/volume_chips.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Лист упражнения S-12 (MOB-0.2) на Liquid Glass (`GlassSheet`): превью видео
/// (только если есть `video_url`, AC-0.2), название, тип блока, подходы и
/// повторы, техника из каталога и инструкция тренера из блока; «Открыть в
/// YouTube». Видео открывается в YouTube или браузере: встроенного плеера в v1
/// нет (`decisions-program.md`, P-06).
class ExerciseSheet extends StatelessWidget {
  const ExerciseSheet({
    super.key,
    required this.exercise,
    required this.block,
    required this.trainerName,
    this.launcher = const UrlLauncherExternalLinkLauncher(),
  });

  final ProgramExercise exercise;
  final ProgramBlock block;
  final String trainerName;
  final ExternalLinkLauncher launcher;

  static Future<void> show(
    BuildContext context, {
    required ProgramExercise exercise,
    required ProgramBlock block,
    required String trainerName,
    ExternalLinkLauncher launcher = const UrlLauncherExternalLinkLauncher(),
  }) => GlassSheet.show<void>(
    context: context,
    // Поверх нижней панели оболочки.
    useRootNavigator: true,
    builder: (_) => ExerciseSheet(
      exercise: exercise,
      block: block,
      trainerName: trainerName,
      launcher: launcher,
    ),
  );

  static bool isYoutube(Uri url) {
    final host = url.host.toLowerCase();
    return host == 'youtu.be' ||
        host == 'youtube.com' ||
        host.endsWith('.youtube.com');
  }

  Future<void> _openVideo(BuildContext context, Uri url) async {
    final message = AppLocalizations.of(context).exerciseVideoOpenFailed;
    final opened = await launcher.open(url);
    if (!opened && context.mounted) AppSnackBar.showError(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final name = localizedName(
      name: exercise.name,
      nameRu: exercise.nameRu,
      localeName: l10n.localeName,
    );
    final description = localizedName(
      name: exercise.description,
      nameRu: exercise.descriptionRu,
      localeName: l10n.localeName,
    );
    final volume = exerciseVolume(
      l10n,
      exercise,
      block.type,
      blockHasParams: block.hasParams,
    );
    final video = exercise.videoUrl;
    final trainer = trainerName.isEmpty ? l10n.trainerDefaultName : trainerName;
    final title = name.isEmpty ? l10n.exerciseDefaultName : name;

    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (video != null) ...[
              ExerciseVideoPreview(
                exercise: exercise,
                semanticLabel: l10n.exerciseWatchVideo(title),
                onTap: () => _openVideo(context, video),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(title, style: textTheme.headlineSmall),
            if (!block.type.isSingle) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ProgramTag(
                  label: [
                    block.type.label(l10n),
                    if (block.leaderboard?.title case final t? when t.isNotEmpty) t,
                  ].join(' · '),
                ),
              ),
            ],
            if (volume.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              VolumeChips(items: volume),
            ],
            if (description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.exerciseTechnique.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tokens.mutedForeground,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(description, style: textTheme.bodyMedium),
            ],
            if (exercise.instruction.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.muted,
                  borderRadius: BorderRadius.circular(AppRadii.component),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TrainerAvatar(name: trainer, size: AppDimens.avatarSm),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            l10n.exerciseTrainerInstruction,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: tokens.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(exercise.instruction, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
            if (video != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: isYoutube(video)
                    ? l10n.exerciseOpenYoutube
                    : l10n.exerciseOpenVideo,
                icon: const Icon(Icons.open_in_new),
                onPressed: () => _openVideo(context, video),
                height: AppButton.compactHeight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
