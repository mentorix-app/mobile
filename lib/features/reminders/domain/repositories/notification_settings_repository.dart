import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';

/// Категории уведомлений на сервере (BE-3.2): действуют на push и Telegram.
/// Бросает только `NotificationSettingsFailure`.
abstract interface class NotificationSettingsRepository {
  Future<Map<NotificationCategory, bool>> load();

  /// Заменяет все категории сразу; возвращает то, что сохранил сервер.
  Future<Map<NotificationCategory, bool>> save(
    Map<NotificationCategory, bool> categories,
  );
}
