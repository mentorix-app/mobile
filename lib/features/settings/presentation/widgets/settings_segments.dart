import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Переключатель настроек: на iOS — `CupertinoSlidingSegmentedControl`, на
/// Android — `SegmentedButton`. [options] — пары (подпись, значение). Подписи
/// сжимаются, а не переполняют сегмент (320 px, шрифт ×2).
class SettingsSegments<T extends Object> extends StatelessWidget {
  const SettingsSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<(String, T)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;

    Widget label(String text) =>
        FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));

    if (isIos) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: selected,
          onValueChanged: (value) {
            if (value != null) onChanged(value);
          },
          children: {for (final (text, value) in options) value: label(text)},
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (final (text, value) in options)
            ButtonSegment(value: value, label: label(text)),
        ],
        selected: {selected},
        onSelectionChanged: (set) => onChanged(set.first),
      ),
    );
  }
}
