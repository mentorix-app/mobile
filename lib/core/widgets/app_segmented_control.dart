import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Матовые сегменты. Значение, отсутствующее в options, оставляет
/// все сегменты невыбранными. Пары и обработчик сохранены.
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
    if (options.isEmpty) return const SizedBox.shrink();
    final tokens = context.themeExt;
    final index = options.indexWhere((option) => option.$2 == selected);

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        emptySelectionAllowed: index < 0,
        selected: index >= 0 ? {index} : {},
        onSelectionChanged: (selection) {
          if (selection.isEmpty) return;
          HapticFeedback.selectionClick();
          onSelected(options[selection.first].$2);
        },
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(0, AppDimens.buttonHeightCompact),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(AppRadii.component)),
            ),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: tokens.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? tokens.primary
                : tokens.card,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? tokens.primaryForeground
                : tokens.foreground,
          ),
          textStyle: WidgetStatePropertyAll(
            Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        segments: [
          for (final (i, option) in options.indexed)
            ButtonSegment(
              value: i,
              label: FittedBox(fit: BoxFit.scaleDown, child: Text(option.$1)),
            ),
        ],
      ),
    );
  }
}
