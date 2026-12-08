import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_labels.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Ряд из 12 эмодзи с горизонтальной прокруткой (MOB-6.5). Каждый — стеклянная
/// кнопка 44 pt; выбранный обведён цветом текста.
class StickerEmojiRow extends StatelessWidget {
  const StickerEmojiRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StickerIcon selected;
  final ValueChanged<StickerIcon> onSelected;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    return SizedBox(
      height: _size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: StickerIcon.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final icon = StickerIcon.values[index];
          final isSelected = icon == selected;
          return Semantics(
            key: ValueKey(icon.key),
            selected: isSelected,
            button: true,
            label: icon.label(l10n),
            excludeSemantics: true,
            child: GlassButton.custom(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(icon);
              },
              label: icon.label(l10n),
              width: _size,
              height: _size,
              useOwnLayer: true,
              quality: GlassQuality.premium,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? tokens.foreground : tokens.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Text(
                  icon.emoji,
                  style: const TextStyle(fontSize: AppDimens.emojiLg),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
