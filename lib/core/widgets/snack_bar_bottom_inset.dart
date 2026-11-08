import 'package:flutter/material.dart';

/// Поднимает плавающие уведомления (`AppSnackBar`) вложенного `Scaffold` на
/// [inset] пикселей: внутренний отступ `SnackBarThemeData.insetPadding` растёт
/// снизу. Нужен экрану внутри оболочки с нижней панелью, у которого свой
/// `ScaffoldMessenger` и нет `bottomNavigationBar`: его `Scaffold` тянется под
/// панель, и уведомление встало бы под стекло.
class SnackBarBottomInset extends StatelessWidget {
  const SnackBarBottomInset({
    super.key,
    required this.inset,
    required this.child,
  });

  final double inset;
  final Widget child;

  /// Отступ плавающего уведомления по умолчанию в Material 3.
  static const _defaultMargin = EdgeInsets.fromLTRB(15, 5, 15, 10);

  @override
  Widget build(BuildContext context) {
    if (inset <= 0) return child;

    final theme = Theme.of(context);
    final margin = theme.snackBarTheme.insetPadding ?? _defaultMargin;

    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          insetPadding: margin.add(EdgeInsets.only(bottom: inset)) as EdgeInsets,
        ),
      ),
      child: child,
    );
  }
}
