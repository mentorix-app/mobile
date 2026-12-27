import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// День отдыха (D-31: нет блоков с упражнениями): тихая строка — без заливки,
/// только тонкая граница, текст приглушённым цветом. Отметить такой день нельзя
/// (сервер ответил бы 404 `day_not_found`).
///
/// [hasNote] — в дне заметка тренера (F11): вторая строка «📝 заметка тренера» и
/// переход в день по [onTap]. Без заметки карточка не нажимается.
class RestDayCard extends StatelessWidget {
  const RestDayCard({
    super.key,
    required this.dayNumber,
    this.hasNote = false,
    this.onTap,
  });

  final int dayNumber;
  final bool hasNote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: tokens.mutedForeground,
    );

    return Card(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.dayLabel(dayNumber)} · ${l10n.dayRest}', style: style),
                      if (hasNote)
                        Text(
                          l10n.programDayRestNote,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: tokens.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.chevron_right, color: tokens.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
