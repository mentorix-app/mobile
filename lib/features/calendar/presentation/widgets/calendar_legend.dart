import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/mini_sticker_badge.dart';
import 'package:mentorix_app/features/today/presentation/theme/today_palette.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Легенда календаря (R-10.4): тренировка, Арена, ждёт ответа, мой стикер.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: context.themeExt.mutedForeground,
    );

    Widget item(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [mark, const SizedBox(width: AppSpacing.xs), Text(label, style: style)],
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        item(
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: TodayPalette.brandLime,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          l10n.calendarLegendWorkout,
        ),
        item(const Text('🏆', style: TextStyle(fontSize: 11)), l10n.calendarLegendArena),
        item(
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: TodayPalette.medalGold,
              shape: BoxShape.circle,
            ),
          ),
          l10n.calendarLegendAwaiting,
        ),
        item(
          const MiniStickerBadge(icon: StickerIcon.run),
          l10n.calendarLegendSticker,
        ),
      ],
    );
  }
}
