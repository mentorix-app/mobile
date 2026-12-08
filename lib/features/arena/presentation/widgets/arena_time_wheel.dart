import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Колесо «мм : сс» для времени комплекса (S-17). Контроллеры создаёт и
/// диспозит лист.
class ArenaTimeWheel extends StatelessWidget {
  const ArenaTimeWheel({
    super.key,
    required this.minutes,
    required this.seconds,
    required this.maxMinutes,
  });

  final FixedExtentScrollController minutes;
  final FixedExtentScrollController seconds;
  final int maxMinutes;

  static const _extent = 44.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      color: ext.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget wheel(FixedExtentScrollController c, int count, String label) =>
        Expanded(
          child: Semantics(
            label: label,
            child: CupertinoPicker.builder(
              scrollController: c,
              itemExtent: _extent,
              onSelectedItemChanged: (_) => HapticFeedback.selectionClick(),
              selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
                background: ext.muted.withValues(alpha: AppOpacity.half),
              ),
              childCount: count,
              itemBuilder: (_, i) =>
                  Center(child: Text(i.toString().padLeft(2, '0'), style: style)),
            ),
          ),
        );

    return SizedBox(
      height: _extent * 3.5,
      child: Row(
        children: [
          wheel(minutes, maxMinutes + 1, l10n.arenaMinutesLabel),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(':', style: style),
          ),
          wheel(seconds, 60, l10n.arenaSecondsLabel),
        ],
      ),
    );
  }
}
