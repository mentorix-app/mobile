import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';

/// `NotificationSettings` / `NotificationSettingsPut`: по полю на категорию.
abstract final class NotificationSettingsModel {
  /// Нет поля или не `bool` — включено, как на сервере до первого выбора.
  static Map<NotificationCategory, bool> fromJson(Map<String, dynamic> json) => {
    for (final category in NotificationCategory.values)
      category: json[category.key] != false,
  };

  /// Сервер требует все поля.
  static Map<String, bool> toJson(Map<NotificationCategory, bool> categories) => {
    for (final category in NotificationCategory.values)
      category.key: categories[category] ?? true,
  };
}
