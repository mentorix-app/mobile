import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';

/// Планировщик локальных напоминаний. Реализация —
/// `LocalNotificationsReminderScheduler` (`flutter_local_notifications`).
abstract class ReminderScheduler {
  /// Запросить разрешение (iOS — системное, Android 13+ — `POST_NOTIFICATIONS`).
  Future<bool> requestPermission();

  /// Снять старые и поставить по [settings]; неактивные — только снять.
  Future<void> schedule(ReminderSettings settings);

  Future<void> cancelAll();
}
