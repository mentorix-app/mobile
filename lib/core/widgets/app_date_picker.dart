import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_platform.dart';
import 'package:mentorix_app/core/widgets/app_date_wheel_sheet.dart';
import 'package:mentorix_app/core/widgets/app_sheet.dart';

/// Выбор даты, родной для платформы: на iOS — барабан в листе, на Android —
/// системный календарь (подход Addicted Gym). `null` — закрыли без выбора.
abstract final class AppDatePicker {
  static Future<DateTime?> show(
    BuildContext context, {
    required String title,
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) => AppPlatform.isCupertino(context)
      ? AppSheet.show<DateTime>(
          context,
          builder: (_) => AppDateWheelSheet(
            title: title,
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: lastDate,
          ),
        )
      : showDatePicker(
          context: context,
          helpText: title,
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
        );
}
