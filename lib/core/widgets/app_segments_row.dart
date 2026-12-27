import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_segment.dart';

/// `AppSegmentedControl` с равными долями: плашка едет к выбранному варианту.
class AppSegmentsRow extends StatelessWidget {
  const AppSegmentsRow({
    super.key,
    required this.labels,
    required this.index,
    required this.onTap,
  });

  final List<String> labels;

  /// Выбранный вариант; меньше нуля — ничего не выбрано.
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (index >= 0)
        Positioned.fill(
          child: AnimatedAlign(
            duration: AppMotion.of(context, AppMotion.short),
            curve: AppMotion.settle,
            alignment: Alignment(
              labels.length == 1 ? 0 : -1 + 2 * index / (labels.length - 1),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.themeExt.primary,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
            ),
          ),
        ),
      Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: AppSegment(
                key: ValueKey(i),
                label: label,
                chosen: i == index,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    ],
  );
}
