import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';

/// Кнопка «Назад» экранов поверх вкладок: закрывает экран и возвращает туда,
/// откуда он открыт. Открыт по прямой ссылке, под ним ничего нет — ведёт на
/// [fallbackLocation], по умолчанию на вкладку «Тренировки».
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.fallbackLocation = RouteNames.trainers});

  final String fallbackLocation;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
      child: BackButton(
        style: IconButton.styleFrom(
          backgroundColor: tokens.card,
          foregroundColor: tokens.cardForeground,
          side: BorderSide(color: tokens.border),
          shape: const CircleBorder(),
          fixedSize: const Size.square(AppDimens.buttonHeightCompact),
        ),
        onPressed: () {
          // `maybePop` спрашивает `PopScope`: пока идёт отправка или удаление,
          // экран закрывать нельзя, а `router.pop()` закрыл бы его.
          if (ModalRoute.of(context)?.canPop ?? false) {
            Navigator.of(context).maybePop();
            return;
          }
          final router = GoRouter.of(context);
          router.canPop() ? router.pop() : router.go(fallbackLocation);
        },
      ),
    );
  }
}
