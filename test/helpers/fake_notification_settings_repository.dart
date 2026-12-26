import 'dart:async';

import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/notification_settings_repository.dart';

/// Сервер в памяти: [failure] — следующие запросы падают, [gate] — `save` ждёт.
class FakeNotificationSettingsRepository
    implements NotificationSettingsRepository {
  Map<NotificationCategory, bool> stored = {
    for (final category in NotificationCategory.values) category: true,
  };
  final saved = <Map<NotificationCategory, bool>>[];
  NotificationSettingsFailure? failure;
  Completer<void>? gate;

  @override
  Future<Map<NotificationCategory, bool>> load() async {
    if (failure case final failure?) throw failure;
    return stored;
  }

  @override
  Future<Map<NotificationCategory, bool>> save(
    Map<NotificationCategory, bool> categories,
  ) async {
    saved.add(categories);
    await gate?.future;
    if (failure case final failure?) throw failure;
    return stored = categories;
  }
}
