import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Фильтр табло по программе: «Все» и программы — сегменты Liquid Glass
/// (`GlassSegmentedControl.scrollable`: названий может быть много).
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
    final ext = context.themeExt;
    final options = <(String, String?)>[
      (l10n.arenaFilterAll, null),
      for (final p in programs) (p.nameFor(l10n.localeName), p.programId),
    ];
    final index = options.indexWhere((o) => o.$2 == selected);
    return GlassSegmentedControl(
      key: ValueKey(options.map((o) => o.$1).join('\u0000')),
      useOwnLayer: true,
      quality: GlassQuality.premium,
      selectedIndex: index < 0 ? 0 : index,
      onSegmentSelected: (i) {
        HapticFeedback.selectionClick();
        onSelected(options[i].$2);
      },
      selectedTextStyle: TextStyle(
        color: ext.foreground,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedTextStyle: TextStyle(
        color: ext.mutedForeground,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      segments: [for (final (label, _) in options) GlassSegment(label: label)],
    );
  }
}
