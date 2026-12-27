import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';

/// Единый показ нижнего листа: матовая поверхность из темы (`popover`, радиус
/// `AppRadii.component`), ручка, затемнение как у диалогов, поверх нижней панели
/// (корневой навигатор). Высота — по содержимому, но не больше 90 % экрана: дальше
/// оно прокручивается. Содержимое — `AppSheetFrame`, в нём же крестик.
/// Подход — листы Addicted Gym: Liquid Glass остаётся только у навигации.
abstract final class AppSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) => showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: AppDimens.sheetMaxWidth,
      maxHeight:
          MediaQuery.sizeOf(context).height * AppDimens.sheetMaxHeightFactor,
    ),
    barrierColor: Theme.of(
      context,
    ).colorScheme.scrim.withValues(alpha: AppOpacity.scrim),
    sheetAnimationStyle: AppMotion.reduced(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: AppMotion.medium,
            reverseDuration: AppMotion.short,
          ),
    builder: builder,
  );
}
