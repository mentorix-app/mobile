import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Системная / Светлая / Тёмная.
class ThemeModeSegments extends StatelessWidget {
  const ThemeModeSegments({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppSegmentedControl<ThemeMode>(
      options: [
        (l10n.themeOptionSystem, ThemeMode.system),
        (l10n.themeOptionLight, ThemeMode.light),
        (l10n.themeOptionDark, ThemeMode.dark),
      ],
      selected: selected,
      onSelected: onChanged,
    );
  }
}
