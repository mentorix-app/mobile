import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';

/// Место, которое нужно в конце прокручиваемого экрана внутри оболочки с нижней
/// панелью (`MainShell`).
///
/// Оболочка рисует панель поверх контента (`extendBody: true`) и отдаёт её высоту
/// вместе с отступом под индикатор «домой» в `MediaQuery.padding.bottom`
/// содержимого. Экран, который сам не съел этот отступ (`SafeArea` с `bottom: true`,
/// `Scaffold` с `bottomNavigationBar`), получает его здесь: последняя карточка
/// останавливается над панелью, а прокрутка уходит под стекло.
///
/// Вне оболочки (экран поверх неё, тесты) в `padding.bottom` только индикатор
/// «домой», и отступ получается обычным нижним полем.
abstract final class AppBottomBarInset {
  /// Зазор между последней строкой и панелью.
  static const double gap = AppSpacing.md;

  static double of(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + gap;
}
