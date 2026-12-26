import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Аватар атлета в Арене: фото, а пока его нет или оно не загрузилось —
/// инициалы в кружке. [name] `null` — нейтральный кружок без инициалов
/// (закрытый рейтинг, R-1.11).
class ArenaAvatar extends StatelessWidget {
  const ArenaAvatar({
    super.key,
    this.name,
    this.avatarUrl,
    this.size = 32,
    this.highlighted = false,
  });

  final String? name;
  final String? avatarUrl;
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
    final url = avatarUrl;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? context.themeExt.brand.sky : ext.secondary,
        border: Border.all(color: ext.background, width: AppDimens.borderThick),
      ),
      foregroundDecoration: url == null || url.isEmpty
          ? null
          : BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(url),
                fit: BoxFit.cover,
                onError: (_, _) {},
              ),
              border: Border.all(
                color: highlighted ? context.themeExt.brand.sky : ext.background,
                width: AppDimens.borderThick,
              ),
            ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: highlighted ? context.themeExt.brand.onMedal : ext.secondaryForeground,
        ),
      ),
    );
  }
}
