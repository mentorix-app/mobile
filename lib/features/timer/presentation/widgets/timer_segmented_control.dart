import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Выбор из нескольких значений на Liquid Glass (`GlassSegmentedControl`):
/// отсчёт 0/5/10 с, отдых 1:00…3:00 / свой. Подход — `AppSegmentedControl`
/// Addicted Gym; цвета — токены Mentorix.
class TimerSegmentedControl<T> extends StatelessWidget {
  const TimerSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, T)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final index = options.indexWhere((option) => option.$2 == selected);
    return GlassSegmentedControl(
      // Подписи меняются с языком — пересчитать размеры.
      key: ValueKey([for (final (label, _) in options) label].join('\u0000')),
      useOwnLayer: true,
      quality: GlassQuality.premium,
      height: 44,
      selectedIndex: index < 0 ? 0 : index,
      onSegmentSelected: (i) {
        HapticFeedback.selectionClick();
        onSelected(options[i].$2);
      },
      selectedTextStyle: textTheme.bodyMedium?.copyWith(
        color: ext.foreground,
        fontWeight: FontWeight.w600,
      ),
      unselectedTextStyle: textTheme.bodyMedium?.copyWith(color: ext.mutedForeground),
      segments: [for (final (label, _) in options) GlassSegment(label: label)],
    );
  }
}
