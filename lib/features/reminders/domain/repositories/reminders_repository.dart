import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';

/// Настройки уведомлений. В v1 до BE-3.2 — только на устройстве.
abstract class RemindersRepository {
  ReminderSettings reminder();

  /// Сохранить и переставить локальные напоминания.
  Future<void> saveReminder(ReminderSettings settings);

  /// Включённые категории. Нет сохранённого — все включены (как на сервере).
  Map<NotificationCategory, bool> categories();

  Future<void> saveCategories(Map<NotificationCategory, bool> categories);

  /// Напоминание без тренеров с программой не показывается (F3): «Сегодня»
  /// сообщает, есть ли программа, и напоминания снимаются или ставятся снова.
  Future<void> syncWithPrograms({required bool hasProgram});
}
