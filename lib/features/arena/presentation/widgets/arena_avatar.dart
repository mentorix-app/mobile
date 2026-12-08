import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';

/// Аватар атлета в Арене: инициалы в кружке. [name] `null` — нейтральный
/// кружок без инициалов (закрытый рейтинг, R-1.11). Фото по `avatar_url`
/// появится с F4 (подписанные ссылки), пока — инициалы.
class ArenaAvatar extends StatelessWidget {
  const ArenaAvatar({
    super.key,
    this.name,
    this.size = 32,
    this.highlighted = false,
  });

  final String? name;
  final double size;

  /// Своя строка — `brand-sky`.
  final bool highlighted;

  static String initials(String name) {
    final parts = name
        .replaceAll('.', ' ')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    return parts.map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final text = name == null ? '' : initials(name!);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? ArenaPalette.brandSky : ext.secondary,
        border: Border.all(color: ext.background, width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: highlighted ? ArenaPalette.onMedal : ext.secondaryForeground,
        ),
      ),
    );
  }
}
