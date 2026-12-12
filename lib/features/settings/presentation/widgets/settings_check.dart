import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';

/// Строка выбора с галочкой у выбранного; для скринридера — взаимоисключающая
/// кнопка, как `OptionRow`.
class SettingsCheckRow extends StatelessWidget {
  const SettingsCheckRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AppMenuItem(
          label: label,
          onTap: onTap,
          showChevron: false,
          trailing: selected
              ? Icon(Icons.check_rounded, color: context.themeExt.primary)
              : null,
        ),
      ),
    );
  }
}
