import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

enum ProgramDayBadgeKind { done, next, todo, rest }

/// Кружок слева от дня в списке недели: ✓ на lime — выполнен, номер в синей
/// рамке — следующий, номер на `muted` — впереди, «—» — отдых. Значок
/// дублирует текст строки и для экранного диктора скрыт.
class ProgramDayBadge extends StatelessWidget {
  const ProgramDayBadge({super.key, required this.kind, required this.dayNumber});

  static const size = 32.0;

  final ProgramDayBadgeKind kind;
  final int dayNumber;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final palette = context.themeExt.brand;

    final (Color? fill, BoxBorder? border, String text, Color color) = switch (kind) {
      ProgramDayBadgeKind.done => (
        palette.success.withValues(alpha: AppOpacity.medium),
        null,
        '✓',
        palette.successText,
      ),
      ProgramDayBadgeKind.next => (
        null,
        Border.all(color: palette.sky, width: AppDimens.borderEmphasis),
        '$dayNumber',
        palette.skyText,
      ),
      ProgramDayBadgeKind.todo => (tokens.muted, null, '$dayNumber', tokens.foreground),
      ProgramDayBadgeKind.rest => (tokens.muted, null, '—', tokens.mutedForeground),
    };

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: fill, border: border, shape: BoxShape.circle),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}
