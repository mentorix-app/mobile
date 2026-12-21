import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/big_sticker.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Мой стикер · видишь только ты» (MOB-6.4): стикер (тап — редактор) или
/// «Приклеить стикер». Ошибка загрузки стикера — та же кнопка: клеить можно и
/// так, сервер заменит.
class DayStickerBlock extends StatelessWidget {
  const DayStickerBlock({
    super.key,
    required this.status,
    required this.sticker,
    required this.onEdit,
  });

  final LoadStatus status;
  final DaySticker? sticker;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.themeExt;
    final sticker = this.sticker;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.calendarSheetMySticker,
          style: textTheme.labelMedium?.copyWith(color: tokens.mutedForeground),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (status == LoadStatus.loading && sticker == null)
          const SkeletonBox(
            height: AppDimens.skeletonCardSm,
            radius: AppRadii.component,
          )
        else if (sticker != null)
          Semantics(
            button: true,
            label: l10n.stickerA11y(sticker.text),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onEdit,
              child: BigSticker(
                icon: sticker.icon,
                color: sticker.color,
                tiltRadians: -0.02,
                child: Text(sticker.text),
              ),
            ),
          )
        else
          AppButton(
            label: '✨ ${l10n.stickerAdd}',
            onPressed: onEdit,
            height: AppDimens.buttonHeightMd,
          ),
      ],
    );
  }
}
