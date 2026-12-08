import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:timezone/timezone.dart' as tz;

/// Еженедельные локальные напоминания через `flutter_local_notifications`
/// (подход — `NotificationService` Addicted Gym): по уведомлению на выбранный
/// день недели, `matchDateTimeComponents: dayOfWeekAndTime`, неточный режим
/// Android (минута опоздания напоминанию не вредит, точные будильники требуют
/// отдельного разрешения).
///
/// Идентификаторы [baseId]…[baseId]+6 — свой диапазон, чтобы не задеть
/// уведомления таймера. Плагин и часовой пояс общие с таймером
/// ([LocalNotifications]), поднимаются один раз до `runApp`.
class LocalNotificationsReminderScheduler
    implements ReminderScheduler, PushPermissionSource {
  LocalNotificationsReminderScheduler(
    this._notifications, {
    Locale Function()? locale,
  }) : _locale = locale ?? (() => PlatformDispatcher.instance.locale);

  final LocalNotifications _notifications;
  final Locale Function() _locale;

  static const baseId = LocalNotifications.reminderFirstId;
  static const _channelId = 'workout_reminders';

  FlutterLocalNotificationsPlugin get _plugin => _notifications.plugin;

  /// Плагин готов. Разрешение здесь **не** спрашивается: только когда атлет
  /// включает напоминание (CLAUDE.md, раздел 9).
  Future<bool> init() => _notifications.ensureInitialized();

  @override
  Future<bool> requestPermission() async {
    await init();
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          true;
    } on Object catch (e, st) {
      AppLogger.error('Reminder permission request failed', e, st);
      return false;
    }
  }

  @override
  Future<bool> isGranted() async {
    await init();
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final options = await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.checkPermissions();
        return options?.isEnabled ?? false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    } on Object catch (e, st) {
      AppLogger.error('Notification permission check failed', e, st);
      return false;
    }
  }

  @override
  Future<void> cancelAll() async {
    await init();
    for (var i = 0; i < 7; i++) {
      try {
        await _plugin.cancel(id: baseId + i);
      } on Object catch (e, st) {
        AppLogger.error('Reminder cancel failed', e, st);
      }
    }
  }

  @override
  Future<void> schedule(ReminderSettings settings) async {
    await cancelAll();
    if (!settings.isActive || !await init()) return;

    final l10n = lookupAppLocalizations(_supported(_locale()));
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.remindersChannelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    for (final weekday in settings.weekdays) {
      try {
        await _plugin.zonedSchedule(
          id: baseId + weekday - 1,
          title: l10n.remindersNotificationTitle,
          body: l10n.remindersNotificationBody,
          scheduledDate: _next(weekday, settings.hour, settings.minute),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } on Object catch (e, st) {
        AppLogger.error('Reminder schedule failed', e, st);
      }
    }
  }

  static Locale _supported(Locale locale) =>
      locale.languageCode == 'ru' ? const Locale('ru') : const Locale('en');

  static tz.TZDateTime _next(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (at.weekday != weekday || !at.isAfter(now)) {
      at = tz.TZDateTime(tz.local, at.year, at.month, at.day + 1, hour, minute);
    }
    return at;
  }
}
