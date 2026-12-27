import 'package:flutter/widgets.dart';

/// Длительности и кривые анимаций приложения в одном месте (подход Addicted Gym).
///
/// Виджет спрашивает длительность у [of]: при «Уменьшении движения» в настройках
/// системы она равна нулю, и элемент сразу оказывается в конечном состоянии.
abstract final class AppMotion {
  /// Отклик на нажатие и выбор: чип, образец цвета, день.
  static const quick = Duration(milliseconds: 150);

  /// Смена цвета, границы или значения на месте, переход между вкладками.
  static const short = Duration(milliseconds: 220);

  /// Заполнение полосы, выезд панели.
  static const medium = Duration(milliseconds: 350);

  /// Появление впервые: карточка списка, медаль.
  static const long = Duration(milliseconds: 600);

  /// Замедляется к концу — для всего, что едет.
  static const settle = Curves.easeOutCubic;

  /// С небольшим перелётом — для того, что «выполнено».
  static const pop = Curves.easeOutBack;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration] или ноль при «Уменьшении движения».
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
