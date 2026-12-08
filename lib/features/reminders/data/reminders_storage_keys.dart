/// Ключи `shared_preferences` напоминаний и категорий.
///
/// TODO(today): перенести в `StorageKeys` после слияния веток v1.
abstract final class RemindersStorageKeys {
  /// JSON `ReminderSettings`.
  static const reminder = 'reminders_workout_settings';

  /// JSON `{ключ категории: bool}` — до BE-3.2.
  static const categories = 'reminders_notification_categories';

  /// Есть ли тренер с программой (последнее, что видел «Сегодня»).
  static const hasProgram = 'reminders_has_program';
}
