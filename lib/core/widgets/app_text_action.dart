import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Текстовое действие в потоке контента: «Показать полностью», «Свернуть»,
/// «Открыть день →». Стоит по левому краю текста, без своих полей и фона; зона
/// нажатия — не ниже 44.
///
/// Второстепенная кнопка экрана («Позже», «Пропустить») — не это, а
/// `AppButton` с видом `AppButtonVariant.text`.
class AppTextAction extends StatelessWidget {
  const AppTextAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;

  /// По умолчанию — цвет текста темы.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, AppDimens.buttonHeightCompact),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: AlignmentDirectional.centerStart,
        foregroundColor: color ?? context.themeExt.foreground,
        textStyle: Theme.of(context).textTheme.titleSmall,
      ),
      child: Text(label),
    );
  }
}
