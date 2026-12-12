import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Системная / Светлая / Тёмная: на iOS — `CupertinoSlidingSegmentedControl`,
/// на Android — `SegmentedButton`. Подписи сжимаются, а не переполняют сегмент
/// (320 px, шрифт ×2).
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
    final labels = {
      ThemeMode.system: l10n.themeOptionSystem,
      ThemeMode.light: l10n.themeOptionLight,
      ThemeMode.dark: l10n.themeOptionDark,
    };
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;

    Widget label(ThemeMode mode) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(labels[mode]!, maxLines: 1),
    );

    if (isIos) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<ThemeMode>(
          groupValue: selected,
          onValueChanged: (mode) {
            if (mode != null) onChanged(mode);
          },
          children: {for (final mode in labels.keys) mode: label(mode)},
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: [
          for (final mode in labels.keys)
            ButtonSegment(value: mode, label: label(mode)),
        ],
        selected: {selected},
        onSelectionChanged: (set) => onChanged(set.first),
      ),
    );
  }
}
