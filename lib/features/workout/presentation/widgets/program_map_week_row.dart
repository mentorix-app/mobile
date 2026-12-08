import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/presentation/program_map.dart';
import 'package:mentorix_app/features/workout/presentation/theme/program_palette.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_map_cell_view.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка карты: «Н2» и клетки дней. Текущая неделя подсвечена заливкой sky;
/// выбранная (её дни — в списке под картой) — подпись цветом текста. Тап по
/// подписи выбирает неделю, по клетке — открывает день.
class ProgramMapWeekRow extends StatelessWidget {
  const ProgramMapWeekRow({
    super.key,
    required this.row,
    required this.isCurrent,
    required this.isSelected,
    required this.onSelect,
    required this.onOpenDay,
  });

  static const labelWidth = 30.0;
  static const gap = AppSpacing.xs;

  final ProgramMapRow row;
  final bool isCurrent;
  final bool isSelected;
  final VoidCallback onSelect;
  final ValueChanged<ProgramDay> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = ProgramPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isCurrent ? palette.sky.withValues(alpha: 0.08) : null,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Semantics(
              button: true,
              selected: isSelected,
              label: l10n.programMapSelectWeek(row.weekNumber),
              excludeSemantics: true,
              child: InkWell(
                onTap: onSelect,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: SizedBox(
                  width: labelWidth,
                  height: ProgramMapCellView.height,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.programMapWeekShort(row.weekNumber),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelected || isCurrent
                              ? tokens.foreground
                              : tokens.mutedForeground,
                          decoration: isSelected ? TextDecoration.underline : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (final cell in row.cells) ...[
              const SizedBox(width: gap),
              Expanded(
                child: ProgramMapCellView(
                  key: ValueKey('cell-${row.weekNumber}-${cell.dayNumber}'),
                  cell: cell,
                  onTap: cell.canOpen ? () => onOpenDay(cell.day!) : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
