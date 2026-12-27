import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_text_action.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/presentation/program_map.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_map_legend.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_map_week_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Карта программы S-10 (R-10.5, MOB-10.2) вместо чипов недель: шапка «Д1…Д7»,
/// строки недель, «ещё N недель» у длинной программы и легенда. Свёрнутость
/// хранится здесь ([ValueNotifier]) и переживает обновление данных.
class ProgramMapCard extends StatefulWidget {
  const ProgramMapCard({
    super.key,
    required this.map,
    required this.selectedWeek,
    required this.onSelectWeek,
    required this.onOpenDay,
  });

  final ProgramMap map;
  final int? selectedWeek;
  final ValueChanged<int> onSelectWeek;
  final ValueChanged<ProgramDay> onOpenDay;

  @override
  State<ProgramMapCard> createState() => _ProgramMapCardState();
}

class _ProgramMapCardState extends State<ProgramMapCard> {
  final _expanded = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _expanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final map = widget.map;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: _expanded,
          builder: (context, expanded, _) {
            final rows = map.visibleRows(expanded: expanded);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      const SizedBox(width: ProgramMapWeekRow.labelWidth),
                      for (var n = 1; n <= map.columns; n++) ...[
                        const SizedBox(width: ProgramMapWeekRow.gap),
                        Expanded(
                          child: Text(
                            l10n.programMapDayShort(n),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: tokens.mutedForeground,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final row in rows)
                  ProgramMapWeekRow(
                    key: ValueKey('week-${row.weekNumber}'),
                    row: row,
                    isCurrent: row.weekNumber == map.currentWeek,
                    isSelected: row.weekNumber == widget.selectedWeek,
                    onSelect: () => widget.onSelectWeek(row.weekNumber),
                    onOpenDay: widget.onOpenDay,
                  ),
                if (map.isLong)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppTextAction(
                      label: expanded
                          ? l10n.programMapShowLess
                          : l10n.programMapMoreWeeks(map.hiddenCount),
                      onPressed: () => _expanded.value = !expanded,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                const ProgramMapLegend(),
              ],
            );
          },
        ),
      ),
    );
  }
}
