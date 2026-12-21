import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Круглый аватар: фото по [avatarUrl] или инициалы на `brand-navy` (C-05:
/// пустая строка — фото нет). Пока фото грузится или не загрузилось — тоже
/// инициалы, без спиннера. Подход перенесён из Addicted Gym (`AppUserAvatar`),
/// цвета — токены Mentorix.
class AppUserAvatar extends StatelessWidget {
  const AppUserAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.size = 46,
    this.ring = false,
  });

  /// Имя, из которого берутся инициалы. Пустое — значок человека.
  final String name;
  final String? avatarUrl;
  final double size;

  /// Обводка `arena-gradient` (свой аватар в профиле, как в концепте S-25).
  final bool ring;

  /// Первые буквы первых двух слов: «Максим Куликов» → «МК».
  static String initialsOf(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    return words.map((word) => word.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.themeExt.brand;
    final initials = initialsOf(name);
    final url = avatarUrl?.trim();

    final fallback = ColoredBox(
      color: brand.navy,
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person_rounded, color: brand.onBrand, size: size * 0.5)
            : Text(
                initials,
                maxLines: 1,
                style: TextStyle(
                  color: brand.onBrand,
                  fontSize: size * 0.33,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );

    final circle = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null || url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                key: ValueKey(url),
                gaplessPlayback: false,
                frameBuilder: (context, child, frame, _) =>
                    frame == null ? fallback : child,
                errorBuilder: (context, _, _) => fallback,
              ),
      ),
    );

    return Semantics(
      image: true,
      label: name,
      child: ring
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: brand.arenaGradient,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.gapMicro),
                child: circle,
              ),
            )
          : circle,
    );
  }
}
