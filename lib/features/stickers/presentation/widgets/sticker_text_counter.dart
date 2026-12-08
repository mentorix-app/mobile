import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/sticker_rules.dart';
import 'package:mentorix_app/features/today/presentation/theme/today_palette.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «N / 200»; жёлтый с 180 символов (MOB-6.5).
class StickerTextCounter extends StatelessWidget {
  const StickerTextCounter({super.key, required this.length});

  final int length;

  @override
  Widget build(BuildContext context) {
    final warn = length >= StickerRules.warnLength;
    return Text(
      AppLocalizations.of(context).stickerEditorCounter(
        length,
        StickerRules.maxLength,
      ),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: warn ? TodayPalette.medalGold : context.themeExt.mutedForeground,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
