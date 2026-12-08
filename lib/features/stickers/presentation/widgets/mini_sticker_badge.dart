import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_metrics.dart';

/// Мини-стикер (R-6.7): эмодзи в белом круге с тенью, наклон −12°, в правом
/// верхнем углу дня на полосе недели и в календаре. Подпись для чтения с
/// экрана даёт клетка дня (MOB-6.7), сам значок скрыт.
class MiniStickerBadge extends StatelessWidget {
  const MiniStickerBadge({super.key, required this.icon});

  final StickerIcon icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: StickerMetrics.miniTiltRadians,
      child: Container(
        width: StickerMetrics.miniSize,
        height: StickerMetrics.miniSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.themeExt.brand.stickerOutline,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.themeExt.brand.stickerInk.withValues(
                alpha: AppOpacity.medium,
              ),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          icon.emoji,
          style: const TextStyle(
            fontSize: StickerMetrics.miniEmojiSize,
            height: AppDimens.lineHeightSolid,
          ),
        ),
      ),
    ),
  );
}
