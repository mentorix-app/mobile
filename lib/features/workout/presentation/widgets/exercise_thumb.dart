import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';

/// Превью упражнения в списке дня: картинка из каталога (`preview_image_url`)
/// или плейсхолдер (AC-0.2); ▶ поверх, если есть видео. Картинка не загрузилась
/// — тоже плейсхолдер.
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({super.key, required this.exercise, this.size = 46});

  final ProgramExercise exercise;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final preview = exercise.previewImageUrl;
    final placeholder = ColoredBox(
      color: tokens.muted,
      child: Center(
        child: Icon(
          Icons.fitness_center,
          size: size * 0.45,
          color: tokens.mutedForeground,
        ),
      ),
    );

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: tokens.border),
            borderRadius: BorderRadius.circular(AppRadii.component),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.component),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (preview == null)
                  placeholder
                else
                  Image.network(
                    preview.toString(),
                    fit: BoxFit.cover,
                    frameBuilder: (_, child, frame, _) =>
                        frame == null ? placeholder : child,
                    errorBuilder: (_, _, _) => placeholder,
                  ),
                if (exercise.videoUrl != null)
                  Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: size * 0.5,
                      color: tokens.foreground.withValues(
                        alpha: AppOpacity.overlay,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
