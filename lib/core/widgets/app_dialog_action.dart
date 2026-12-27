import 'package:flutter/foundation.dart';

/// Действие матового диалога; обработчик и результат задаёт вызывающий код.
/// `onPressed: null` — кнопка неактивна.
class AppDialogAction {
  const AppDialogAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// То, ради чего диалог открыт («Сохранить»).
  final bool isPrimary;

  /// Нельзя отменить («Удалить»): красная подпись и граница.
  final bool isDestructive;

  /// Отказ от действия («Отмена»): не главное и не удаление.
  bool get isCancel => !isPrimary && !isDestructive;
}
