import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/presentation/theme/program_palette.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Легенда карты программы: выполнено, отдых, далее, Арена, заметка.
class ProgramMapLegend extends StatelessWidget {
  const ProgramMapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = ProgramPalette.of(context);
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: tokens.mutedForeground,
    );

    Widget item(String mark, Color? markColor, String text) => Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$mark ',
            style: TextStyle(color: markColor, fontWeight: FontWeight.w700),
          ),
          TextSpan(text: text),
        ],
      ),
      style: style,
    );

    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          item('■', palette.limeText, l10n.programMapLegendDone),
          item('⬚', tokens.mutedForeground, l10n.programMapLegendRest),
          item('□', palette.skyText, l10n.programMapLegendNext),
          item('🏆', null, l10n.programMapLegendArena),
          item('📝', null, l10n.programMapLegendNote),
        ],
      ),
    );
  }
}
