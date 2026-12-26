import 'package:mentorix_app/features/push/domain/entities/push_device.dart';

/// Регистрация этого телефона на сервере. Бросает `PushFailure`.
abstract class PushDevicesRepository {
  /// Телефон, возможно, зарегистрирован: запрос на регистрацию уже уходил.
  bool get mayBeRegistered;

  Future<void> register(PushDevice device);

  Future<void> unregister();

  /// Регистрации больше нет (сессия закончилась): запрос не отправляется.
  Future<void> forget();
}
