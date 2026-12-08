import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_color_fill.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_fold_painter.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_metrics.dart';

/// Большой стикер (MOB-DS.2): белая обводка, радиус 20, загнутый угол, тень,
/// лёгкий наклон, эмодзи слева. Текст — [child] (в редакторе — поле ввода).
/// Выглядит как наклейка, а не как переписка с тренером (D-27).
class BigSticker extends StatelessWidget {
  const BigSticker({
    super.key,
    required this.icon,
    required this.color,
    required this.child,
    this.caption,
    this.tiltRadians = 0,
  });

  final StickerIcon icon;
  final StickerColor color;
  final Widget child;

  /// Подпись над текстом («Мой стикер · сегодня»).
  final String? caption;

  /// Наклон: −1,5°…+1,2° в списках, 0 в редакторе.
  final double tiltRadians;

  @override
  Widget build(BuildContext context) {
    final fill = context.themeExt.brand.sticker(color);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(StickerMetrics.radius);

    final body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: context.themeExt.brand.stickerInk.withValues(alpha: AppOpacity.medium),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: Border.all(
              color: context.themeExt.brand.stickerOutline,
              width: StickerMetrics.outline,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        icon.emoji,
                        style: const TextStyle(
                          fontSize: StickerMetrics.emojiSize,
                          height: AppDimens.lineHeightTight,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: textTheme.bodyLarge?.copyWith(
                          color: context.themeExt.brand.stickerInk,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (caption != null)
                              Text(
                                caption!,
                                style: textTheme.labelMedium?.copyWith(
                                  color: context.themeExt.brand.stickerInk.withValues(
                                    alpha: AppOpacity.secondary,
                                  ),
                                ),
                              ),
                            child,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                width: StickerMetrics.fold,
                height: StickerMetrics.fold,
                child: CustomPaint(
                  painter: StickerFoldPainter(
                    color: fill,
                    shade: context.themeExt.brand.stickerInk.withValues(alpha: AppOpacity.soft),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return tiltRadians == 0
        ? body
        : Transform.rotate(angle: tiltRadians, child: body);
  }
}
