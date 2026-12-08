import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Аватар тренера без фото: инициалы на `brand-navy` (раздел 5 спеки). Фото
/// тренера в ответе программы нет — только имя.
class TrainerAvatar extends StatelessWidget {
  const TrainerAvatar({super.key, required this.name, this.size = 30});

  final String name;
  final double size;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.themeExt.brand.navy,
          shape: BoxShape.circle,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Text(
              initials(name),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: context.themeExt.brand.onBrand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
