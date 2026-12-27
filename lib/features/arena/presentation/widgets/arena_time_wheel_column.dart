import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Одно колесо (минуты или секунды) в `ArenaTimeWheel`: числа от 0 до [count] − 1,
/// с ведущим нулём.
class ArenaTimeWheelColumn extends StatelessWidget {
  const ArenaTimeWheelColumn({
    super.key,
    required this.controller,
    required this.count,
    required this.label,
  });

  final FixedExtentScrollController controller;
  final int count;

  /// Что это за колесо — для экранных читалок.
  final String label;

  /// Высота строки колеса.
  static const itemExtent = AppDimens.buttonHeightCompact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final style = Theme.of(
      context,
    ).textTheme.headlineMedium?.copyWith(
      color: tokens.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Expanded(
      child: Semantics(
        label: label,
        child: CupertinoPicker.builder(
          scrollController: controller,
          itemExtent: itemExtent,
          onSelectedItemChanged: (_) => HapticFeedback.selectionClick(),
          selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
            background: tokens.muted.withValues(alpha: AppOpacity.half),
          ),
          childCount: count,
          itemBuilder: (_, i) =>
              Center(child: Text(i.toString().padLeft(2, '0'), style: style)),
        ),
      ),
    );
  }
}
