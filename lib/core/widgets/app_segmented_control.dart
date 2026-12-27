import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_segments_row.dart';
import 'package:mentorix_app/core/widgets/app_segments_scroll_row.dart';

/// Выбор «одно из» — единственный в приложении: тема, язык, период, фильтр Арены,
/// кап, отдых таймера. Матовая дорожка, под выбранным вариантом — плашка
/// `primary`, которая переезжает к новому. Подход — `AppFlatSegmentedControl`
/// Addicted Gym.
///
/// Ширина делится поровну, пока подписи помещаются. Не помещается хотя бы одна
/// (длинное название программы, крупный шрифт) — варианты идут по ширине подписи
/// и прокручиваются вбок, выбранный подъезжает в видимую область. Текст не
/// обрезается. Значения [selected], которого нет в [options], не отмечает ничего.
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

  /// Насколько подпись может сжаться ради равных долей, прежде чем ряд станет
  /// прокручиваемым.
  static const _minLabelScale = 0.85;

  static TextStyle? labelStyle(BuildContext context, {required bool chosen}) {
    final tokens = context.themeExt;

    return Theme.of(context).textTheme.bodySmall?.copyWith(
      color: chosen ? tokens.primaryForeground : tokens.foreground,
      fontWeight: FontWeight.w600,
    );
  }

  bool _fitsEqualShares(BuildContext context, double width) {
    final share = width / options.length;
    final style = labelStyle(context, chosen: true);
    final scaler = MediaQuery.textScalerOf(context);
    for (final (label, _) in options) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final needed = painter.width * _minLabelScale + 2 * AppSpacing.sm;
      painter.dispose();
      if (needed > share) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final tokens = context.themeExt;
    final index = options.indexWhere((option) => option.$2 == selected);
    final labels = [for (final (label, _) in options) label];

    void select(int i) {
      if (i == index) return;
      HapticFeedback.selectionClick();
      onSelected(options[i].$2);
    }

    return Container(
      padding: const EdgeInsets.all(AppDimens.segmentInset),
      decoration: BoxDecoration(
        color: tokens.muted,
        borderRadius: BorderRadius.circular(AppRadii.component),
        border: Border.all(color: tokens.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            _fitsEqualShares(context, constraints.maxWidth)
            ? AppSegmentsRow(labels: labels, index: index, onTap: select)
            : AppSegmentsScrollRow(labels: labels, index: index, onTap: select),
      ),
    );
  }
}
