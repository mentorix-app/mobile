import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Единственный способ показать уведомление: `ScaffoldMessenger` напрямую
/// в остальном коде не используется.
///
/// Уведомление инверсное к теме (`foreground` на месте фона, `background` —
/// текст и иконка): на фоне карточек и кнопок оно читается как отдельный
/// системный элемент. Вид события различает иконка.
abstract final class AppSnackBar {
  static void showError(BuildContext context, String message) =>
      _show(context, message, Icons.error_outline);

  static void showSuccess(BuildContext context, String message) =>
      _show(context, message, Icons.check_circle_outline);

  static void showInfo(BuildContext context, String message) =>
      _show(context, message, Icons.info_outline);

  static void showWarning(BuildContext context, String message) =>
      _show(context, message, Icons.warning_amber_rounded);

  static void _show(BuildContext context, String message, IconData icon) {
    final tokens = context.themeExt;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, size: AppDimens.iconLg, color: tokens.background),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: tokens.background),
                ),
              ),
            ],
          ),
          backgroundColor: tokens.foreground,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.component),
          ),
        ),
      );
  }
}
