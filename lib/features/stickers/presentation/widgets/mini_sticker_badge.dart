import 'package:flutter/material.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_metrics.dart';
import 'package:mentorix_app/features/today/presentation/theme/today_palette.dart';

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
          color: TodayPalette.stickerOutline,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: TodayPalette.stickerInk.withValues(alpha: 0.25),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          icon.emoji,
          style: const TextStyle(
            fontSize: StickerMetrics.miniEmojiSize,
            height: 1,
          ),
        ),
      ),
    ),
  );
}
