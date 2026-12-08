import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// [ScreenAwake] на `wakelock_plus`.
class WakelockScreenAwake implements ScreenAwake {
  const WakelockScreenAwake();

  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } on Object catch (e, st) {
      AppLogger.error('Wakelock enable failed', e, st);
    }
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } on Object catch (e, st) {
      AppLogger.error('Wakelock disable failed', e, st);
    }
  }
}
