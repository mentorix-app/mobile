import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';

/// Локальное напоминание о тренировке. Живёт только на устройстве.
abstract class RemindersRepository {
  ReminderSettings reminder();

  /// Сохранить и переставить локальные напоминания.
  Future<void> saveReminder(ReminderSettings settings);

  /// Напоминание без тренеров с программой не показывается (F3): «Сегодня»
  /// сообщает, есть ли программа, и напоминания снимаются или ставятся снова.
  Future<void> syncWithPrograms({required bool hasProgram});
}
