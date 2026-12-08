import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Сегменты на стекле (`GlassSegmentedControl`): «Тренировки / Здоровье» и т.п.
/// [options] — пары (подпись, значение). [selected] не из списка — ни один
/// сегмент не выделен. Из Addicted Gym.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, T)> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final index = options.indexWhere((option) => option.$2 == selected);
    final chosen = index >= 0;
    final unselectedStyle = TextStyle(
      color: tokens.mutedForeground,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );

    return GlassSegmentedControl(
      // Новый набор подписей (смена языка) — новый виджет: пакет кэширует
      // ширины сегментов.
      key: ValueKey([for (final (label, _) in options) label].join('\u0000')),
      useOwnLayer: true,
      quality: GlassQuality.premium,
      height: 44,
      selectedIndex: chosen ? index : 0,
      indicatorColor: chosen ? null : Colors.transparent,
      onSegmentSelected: (i) {
        HapticFeedback.selectionClick();
        onSelected(options[i].$2);
      },
      selectedTextStyle: chosen
          ? TextStyle(
              color: tokens.foreground,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            )
          : unselectedStyle,
      unselectedTextStyle: unselectedStyle,
      segments: [for (final (label, _) in options) GlassSegment(label: label)],
    );
  }
}
