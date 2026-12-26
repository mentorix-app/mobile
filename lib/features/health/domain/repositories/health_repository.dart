import 'package:mentorix_app/features/health/domain/entities/health_day.dart';

/// Health (F5): чтение с телефона, отправка дневных итогов, история с сервера.
/// Подключение хранится на устройстве отдельно для каждого аккаунта. Методы
/// бросают только `HealthFailure`.
abstract class HealthRepository {
  bool get isConnected;

  /// Когда дни в последний раз дошли до сервера.
  DateTime? get lastSyncAt;

  int get stepsGoal;
  Future<void> setStepsGoal(int value);

  /// Системный запрос разрешений; после успеха синхронизация включена.
  Future<void> connect();

  /// Останавливает синхронизацию. Данные на сервере остаются (R-5.4).
  Future<void> disconnect();

  /// Останавливает синхронизацию и удаляет все дни с сервера. Сначала
  /// остановка: синхронизация после удаления записала бы дни снова.
  Future<void> deleteServerData();

  /// R-5.2: в первый раз — 30 дней, дальше — с последней синхронизации минус
  /// 2 дня. Не подключено — ничего не делает.
  Future<void> sync();

  /// Сегодняшний день прямо с телефона, без сети.
  Future<HealthDay> readToday();

  /// Дни с сервера, обе даты включены; дней без данных в ответе нет.
  Future<List<HealthDay>> history({
    required DateTime from,
    required DateTime to,
  });
}
