import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Цвета темы для барабанов iOS: сами они берут системные и в тёмной теме
/// приложения рисовали бы чёрные цифры.
class AppWheelTheme extends StatelessWidget {
  const AppWheelTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CupertinoTheme(
      data: CupertinoThemeData(
        brightness: theme.brightness,
        textTheme: CupertinoTextThemeData(
          dateTimePickerTextStyle: theme.textTheme.headlineMedium?.copyWith(
            color: context.themeExt.foreground,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      child: child,
    );
  }
}
