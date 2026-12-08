import 'package:flutter/widgets.dart';

/// Длительности и кривые анимаций Арены; при «Уменьшить движение» — ноль.
/// Подход перенесён из `AppMotion` Addicted Gym.
///
/// TODO(arena): заменить общим `AppMotion` в `lib/core/theme`, когда он появится.
abstract final class ArenaMotion {
  static const short = Duration(milliseconds: 220);
  static const medium = Duration(milliseconds: 350);
  static const long = Duration(milliseconds: 600);
  static const reveal = Duration(milliseconds: 1400);

  static const settle = Curves.easeOutCubic;
  static const pop = Curves.easeOutBack;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
