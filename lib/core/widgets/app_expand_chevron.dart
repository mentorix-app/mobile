import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Шеврон раскрытия: вниз — свёрнуто, при раскрытии плавно поворачивается вверх.
/// Нажатие и подпись для читалок — у строки, в которой он стоит.
class AppExpandChevron extends StatelessWidget {
  const AppExpandChevron({super.key, required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: expanded ? 0.5 : 0,
    duration: AppMotion.of(context, AppMotion.short),
    curve: AppMotion.settle,
    child: Icon(Icons.expand_more, color: context.themeExt.mutedForeground),
  );
}
