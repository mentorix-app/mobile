import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';

/// Push на устройстве: токен APNs и нажатия.
abstract class PushMessaging {
  /// Токен: ответ на каждый [register] и смена токена системой.
  Stream<ApnsToken> get tokens;

  /// `route` нажатых push. Нажатие, которым открыли закрытое приложение, приходит
  /// после [attach].
  Stream<String> get taps;

  /// Начать приём. Вызывать после подписки на [tokens] и [taps].
  Future<void> attach();

  /// Запросить токен. Системного окна не показывает.
  Future<void> register();

  /// Телефон перестаёт получать push. Локальных уведомлений не касается.
  Future<void> unregister();

  /// Разрешение ещё не спрашивали: система покажет окно.
  Future<bool> canAskPermission();
}
