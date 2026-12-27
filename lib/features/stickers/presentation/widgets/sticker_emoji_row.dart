import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_labels.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Ряд из 12 эмодзи с горизонтальной прокруткой (MOB-6.5). Каждый — матовая
/// кнопка 44 pt; выбранный обведён цветом текста.
class StickerEmojiRow extends StatelessWidget {
  const StickerEmojiRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StickerIcon selected;
  final ValueChanged<StickerIcon> onSelected;

  void _select(StickerIcon icon) {
    HapticFeedback.selectionClick();
    onSelected(icon);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    return SizedBox(
      height: AppDimens.buttonHeightCompact,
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
            onTap: () => _select(icon),
            child: Material(
              color: tokens.secondary,
              shape: CircleBorder(
                side: BorderSide(
                  color: isSelected ? tokens.foreground : tokens.border,
                  width: isSelected
                      ? AppDimens.borderThick
                      : AppDimens.hairline,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _select(icon),
                child: SizedBox.square(
                  dimension: AppDimens.buttonHeightCompact,
                  child: Center(
                    child: Text(
                      icon.emoji,
                      style: const TextStyle(fontSize: AppDimens.emojiLg),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
