import 'package:flutter/painting.dart';
import 'package:mentorix_app/core/theme/app_brand_palette.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';

/// Заливка стикера (F6) из токенов `sticker-*` темы.
extension StickerColorFill on AppBrandPalette {
  Color sticker(StickerColor color) => switch (color) {
    StickerColor.yellow => stickerYellow,
    StickerColor.lime => stickerLime,
    StickerColor.sky => stickerSky,
    StickerColor.pink => stickerPink,
    StickerColor.violet => stickerViolet,
  };
}
