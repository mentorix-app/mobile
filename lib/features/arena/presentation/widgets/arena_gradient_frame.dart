import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';

/// Рамка комплекса Арены: `arena-gradient` толщиной 1,5 вокруг карточки.
/// [active] `false` — обычная граница темы (закрытый рейтинг).
class ArenaGradientFrame extends StatelessWidget {
  const ArenaGradientFrame({
    super.key,
    required this.child,
    this.active = true,
    this.radius = AppRadii.xl,
  });

  final Widget child;
  final bool active;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: active ? ArenaPalette.gradient : null,
        color: active ? null : ext.border,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(
        padding: EdgeInsets.all(active ? 1.5 : 1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ext.card,
            borderRadius: BorderRadius.circular(radius - 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
