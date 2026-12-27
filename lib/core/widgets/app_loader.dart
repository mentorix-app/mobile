import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_platform.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Маленький индикатор ожидания в кнопке или на фото — родной для платформы:
/// `CupertinoActivityIndicator` на iOS, круговой Material на Android.
/// Для загрузки целого экрана используются скелетоны.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.size = AppDimens.iconLg, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.themeExt.primary;

    // Что именно загружается, читалке говорит кнопка или экран, а не индикатор.
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: AppPlatform.isCupertino(context)
            ? CupertinoActivityIndicator(
                radius: size / 2,
                color: color,
                animating: !AppMotion.reduced(context),
              )
            : CircularProgressIndicator(
                strokeWidth: AppDimens.borderThick,
                color: color,
                // «Уменьшение движения»: неподвижная дуга вместо вращения.
                value: AppMotion.reduced(context) ? 0.75 : null,
              ),
      ),
    );
  }
}
