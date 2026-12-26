import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_avatar.dart';

/// Стек аватаров тизера без имён (фото или нейтральный кружок) и «+N» за ним (закрытый рейтинг).
class ArenaAvatarStack extends StatelessWidget {
  static const maxShown = 5;

  const ArenaAvatarStack({
    super.key,
    required this.avatars,
    this.extra = 0,
    this.size = 30,
  });

  /// Показываются первые [maxShown].
  final List<TeaserAvatar> avatars;
  /// Сколько ещё закрыли, кроме показанных.
  final int extra;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final shown = avatars.length.clamp(0, maxShown);
    final step = size * 0.7;
    return SizedBox(
      height: size,
      width: shown == 0 ? 0 : step * (shown - 1) + size + (extra > 0 ? step : 0),
      child: Stack(
        children: [
          for (var i = 0; i < shown; i++)
            Positioned(
              left: step * i,
              child: ArenaAvatar(avatarUrl: avatars[i].avatarUrl, size: size),
            ),
          if (extra > 0)
            Positioned(
              left: step * shown,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ext.muted,
                  border: Border.all(color: ext.background, width: AppDimens.borderThick),
                ),
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w600,
                    color: ext.mutedForeground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
