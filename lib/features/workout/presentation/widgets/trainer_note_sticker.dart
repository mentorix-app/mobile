import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/expandable_text.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_avatar.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Заметка тренера в дне (F11, R-11.5): светлый стикер без наклона — фон
/// #F1F5F9, белая обводка 4, радиус 20, тень, загнутый правый нижний угол;
/// слева аватар тренера, подпись «Имя · заметка тренера». Длинный текст
/// сворачивается («Ещё»). Не путается с личным цветным стикером атлета (F6).
class TrainerNoteSticker extends StatelessWidget {
  const TrainerNoteSticker({
    super.key,
    required this.text,
    required this.trainerName,
  });

  static const radius = 20.0;
  static const fold = 22.0;

  final String text;
  final String trainerName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final name = trainerName.isEmpty ? l10n.trainerDefaultName : trainerName;
    final brand = context.themeExt.brand;
    final ink = brand.stickerInk;

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: brand.stickerShadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipPath(
          clipper: const StickerCornerClipper(fold: fold),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: brand.stickerTrainer,
                  border: Border.all(
                    color: brand.stickerOutline,
                    width: AppDimens.stickerOutline,
                  ),
                  borderRadius: BorderRadius.circular(radius),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrainerAvatar(name: name),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dayTrainerNoteCaption(name),
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: ink.withValues(
                                alpha: AppOpacity.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ExpandableText(
                            text: text,
                            style: textTheme.bodyMedium?.copyWith(color: ink),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: fold,
                    child: CustomPaint(
                      painter: StickerFoldPainter(
                        shade: brand.stickerFoldShade,
                        paper: brand.stickerFoldPaper,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Срезает правый нижний угол стикера под загнутый уголок.
class StickerCornerClipper extends CustomClipper<Path> {
  const StickerCornerClipper({required this.fold});

  final double fold;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height - fold)
    ..lineTo(size.width - fold, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(StickerCornerClipper oldClipper) => oldClipper.fold != fold;
}

/// Загнутый уголок стикера: треугольник бумаги с тенью по диагонали.
class StickerFoldPainter extends CustomPainter {
  const StickerFoldPainter({required this.shade, required this.paper});

  /// Тень у сгиба и сама бумага уголка (`sticker-fold-shade` / `-paper`).
  final Color shade;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height)
      ..lineTo(0, 9)
      ..quadraticBezierTo(0, 0, 9, 0)
      ..close();
    canvas.drawPath(
      fold,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [shade, paper],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(StickerFoldPainter oldDelegate) =>
      oldDelegate.shade != shade || oldDelegate.paper != paper;
}
