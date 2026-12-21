import 'package:mentorix_app/features/app_config/presentation/stickers_enabled.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/presentation/day_semantics_label.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/mini_sticker_badge.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// День календаря месяца по R-10.4: lime — есть отметка; 🏆 — внесён
/// результат Арены; жёлтая точка — ждёт ответа тренера; эмодзи в белом круге в
/// углу — мой стикер; сегодня — заливка цветом текста.
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.date,
    required this.completions,
    required this.sticker,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final List<DayCompletion> completions;
  final DaySticker? sticker;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  static const height = 50.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final done = completions.isNotEmpty;
    final awaiting = completions.any((c) => c.awaitsReply);
    final arena = completions.any((c) => c.arenaResults.isNotEmpty);

    final Color fill;
    final Color ink;
    if (isToday) {
      fill = tokens.foreground;
      ink = tokens.background;
    } else if (done) {
      fill = context.themeExt.brand.success.withValues(
        alpha: AppOpacity.medium,
      );
      ink = context.themeExt.brand.successText;
    } else {
      fill = Colors.transparent;
      ink = tokens.foreground;
    }

    return Semantics(
      button: true,
      selected: isSelected,
      label: daySemanticsLabel(
        l10n: AppLocalizations.of(context),
        date: date,
        completions: completions,
        sticker: sticker,
        isToday: isToday,
      ),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.component),
        child: SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: AppDimens.calendarDayCell,
                height: AppDimens.calendarDayCell,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(AppRadii.component),
                  border: isSelected && !isToday
                      ? Border.all(
                          color: tokens.ring,
                          width: AppDimens.borderEmphasis,
                        )
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: ink,
                    fontWeight: done || isToday ? FontWeight.w600 : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (sticker != null && stickersEnabled(context))
                Positioned(
                  top: 0,
                  right: 0,
                  child: MiniStickerBadge(icon: sticker!.icon),
                ),
              if (awaiting || arena)
                Positioned(
                  bottom: 0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (arena)
                        const Text(
                          '🏆',
                          style: TextStyle(fontSize: AppDimens.emojiXs),
                        ),
                      if (awaiting)
                        Container(
                          width: AppDimens.dot,
                          height: AppDimens.dot,
                          margin: const EdgeInsets.only(
                            left: AppDimens.gapMicro,
                          ),
                          decoration: BoxDecoration(
                            color: context.themeExt.brand.medalGold,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
