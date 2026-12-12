import 'package:mentorix_app/features/app_config/presentation/stickers_enabled.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/presentation/day_semantics_label.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/mini_sticker_badge.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// День на полосе недели (MOB-10.1): буква дня, число (сегодня — заливка цветом
/// текста, день с отметкой — lime), точка под днём с отметкой, мини-стикер в
/// углу. Тап — лист дня S-32.
class WeekDayCell extends StatelessWidget {
  const WeekDayCell({
    super.key,
    required this.date,
    required this.completions,
    required this.sticker,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final List<DayCompletion> completions;
  final DaySticker? sticker;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final done = completions.isNotEmpty;

    final Color fill;
    final Color ink;
    if (isToday) {
      fill = tokens.foreground;
      ink = tokens.background;
    } else if (done) {
      fill = context.themeExt.brand.success.withValues(alpha: AppOpacity.soft);
      ink = context.themeExt.brand.successText;
    } else {
      fill = Colors.transparent;
      ink = tokens.foreground;
    }

    return Semantics(
      button: true,
      label: daySemanticsLabel(
        l10n: l10n,
        date: date,
        completions: completions,
        sticker: sticker,
        isToday: isToday,
      ),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppDimens.weekDayInkRadius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat.E(l10n.localeName).format(date),
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  color: isToday ? tokens.foreground : tokens.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: AppDimens.weekDayCell,
                  height: AppDimens.weekDayCell,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                  child: Text(
                    '${date.day}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (sticker != null && stickersEnabled(context))
                  Positioned(
                    top: -6,
                    right: -8,
                    child: MiniStickerBadge(icon: sticker!.icon),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: AppDimens.dot,
              height: AppDimens.dot,
              decoration: BoxDecoration(
                color: done ? context.themeExt.brand.success : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
