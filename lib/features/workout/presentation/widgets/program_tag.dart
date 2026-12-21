import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Маленькая метка-«чип» без нажатия: тип блока («Strength»), «🏆 Арена»,
/// «🏆 Fran». По умолчанию фон `muted`, текст `foreground`; [background] и
/// [foreground] — для цветных меток.
class ProgramTag extends StatelessWidget {
  const ProgramTag({
    super.key,
    required this.label,
    this.background,
    this.foreground,
  });

  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? tokens.muted,
        borderRadius: BorderRadius.circular(AppRadii.component),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: foreground ?? tokens.foreground,
          ),
        ),
      ),
    );
  }
}
