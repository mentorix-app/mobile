import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Фильтр табло по программе: «Все» и программы. Длинные названия и много
/// программ прокручиваются вбок ([AppSegmentedControl]).
class ArenaProgramFilter extends StatelessWidget {
  const ArenaProgramFilter({
    super.key,
    required this.programs,
    required this.selected,
    required this.onSelected,
  });

  final List<ArenaProgramOption> programs;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Выбранной программы больше нет в списке — показано «Все».
    final known = programs.any((p) => p.programId == selected);

    return AppSegmentedControl<String?>(
      options: [
        (l10n.arenaFilterAll, null),
        for (final p in programs) (p.nameFor(l10n.localeName), p.programId),
      ],
      selected: known ? selected : null,
      onSelected: onSelected,
    );
  }
}
