import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';

/// Большое превью видео в листе упражнения: картинка каталога или ровная
/// заливка и ▶ по центру. Тап открывает видео.
class ExerciseVideoPreview extends StatelessWidget {
  const ExerciseVideoPreview({
    super.key,
    required this.exercise,
    required this.semanticLabel,
    required this.onTap,
  });

  final ProgramExercise exercise;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final preview = exercise.previewImageUrl;
    final radius = BorderRadius.circular(AppRadii.component);
    final fallback = ColoredBox(color: tokens.muted);

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: tokens.muted,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (preview == null)
                    fallback
                  else
                    Image.network(
                      preview.toString(),
                      fit: BoxFit.cover,
                      frameBuilder: (_, child, frame, _) =>
                          frame == null ? fallback : child,
                      errorBuilder: (_, _, _) => fallback,
                    ),
                  Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: AppDimens.iconPlay,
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
      ),
    );
  }
}
