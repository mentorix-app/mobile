import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_labels.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_color_fill.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Пять цветов стикера (D-29). Равные слоты через `Expanded` (CLAUDE.md, 7).
class StickerColorRow extends StatelessWidget {
  const StickerColorRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StickerColor selected;
  final ValueChanged<StickerColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    return Row(
      children: [
        for (final color in StickerColor.values)
          Expanded(
            key: ValueKey(color.key),
            child: Semantics(
              button: true,
              selected: color == selected,
              label: color.label(l10n),
              excludeSemantics: true,
              child: InkResponse(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(color);
                },
                radius: AppDimens.stickerSwatchInkRadius,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.quick),
                      width: AppDimens.stickerSwatch,
                      height: AppDimens.stickerSwatch,
                      decoration: BoxDecoration(
                        color: context.themeExt.brand.sticker(color),
                        shape: BoxShape.circle,
                        // Кольцо есть только у выбранного: белая обводка у всех
                        // в тёмной теме не отличалась от кольца выбора.
                        border: Border.all(
                          color: color == selected
                              ? tokens.foreground
                              : Colors.transparent,
                          width: AppDimens.stickerSwatchRing,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
