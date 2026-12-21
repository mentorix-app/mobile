import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';

/// Кнопка «назад» для первой страницы `ShellRoute`.
///
/// У такой страницы свой вложенный `Navigator` с единственным маршрутом, поэтому
/// `AppBar` сам кнопку не рисует (ему «некуда» возвращаться), хотя на уровень выше
/// есть предыдущий экран. Кнопка закрывает страницу оболочки целиком; если
/// возвращаться некуда (экран открыт по прямой ссылке), ведёт на [fallbackLocation]
/// — по умолчанию на вкладку «Тренировки» (экраны с этой кнопкой — программа и
/// день, они живут в ней; «Сегодня» на `/` для них не «назад»).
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
          final router = GoRouter.of(context);
          router.canPop() ? router.pop() : router.go(fallbackLocation);
        },
      ),
    );
  }
}
