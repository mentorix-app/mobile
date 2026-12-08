import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Пункт [AppMenu].
class AppMenuOption<T> {
  const AppMenuOption({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool destructive;
}

/// Всплывающее меню на стекле (`GlassMenu`): у выбранного пункта галочка,
/// выбор — с лёгким хаптиком. Кнопку открытия рисует [triggerBuilder]
/// (обычно `AppGlassIconButton` с `onPressed: toggle`). Подход — меню
/// сортировки Addicted Gym.
class AppMenu<T> extends StatelessWidget {
  const AppMenu({
    super.key,
    required this.options,
    required this.onSelected,
    required this.semanticLabel,
    required this.triggerBuilder,
    this.selected,
    this.menuWidth = 230,
  });

  final List<AppMenuOption<T>> options;
  final ValueChanged<T> onSelected;
  final String semanticLabel;
  final Widget Function(BuildContext context, VoidCallback toggle)
  triggerBuilder;

  /// Значение с галочкой; `null` — без галочки.
  final T? selected;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return GlassMenu(
      menuWidth: menuWidth,
      menuSemanticLabel: semanticLabel,
      items: [
        for (final option in options)
          GlassMenuItem(
            title: option.label,
            icon: option.icon == null ? null : Icon(option.icon),
            isDestructive: option.destructive,
            semanticsSelected: option.value == selected,
            trailing: option.value == selected
                ? Icon(
                    Icons.check_rounded,
                    size: AppDimens.iconMd,
                    color: tokens.foreground,
                  )
                : null,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(option.value);
            },
          ),
      ],
      triggerBuilder: triggerBuilder,
    );
  }
}
