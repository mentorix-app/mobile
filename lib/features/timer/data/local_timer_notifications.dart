import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:timezone/timezone.dart' as tz;

/// [TimerNotifications] на `flutter_local_notifications`.
///
/// Плагин общий с напоминаниями и инициализируется один раз
/// ([LocalNotifications]). Время уведомлений — абсолютный момент, поэтому
/// часовой пояс устройства не нужен: планируется в UTC.
///
/// Id таймера — [firstId]…[firstId] + [maxAlerts] − 1, чужие уведомления
/// (напоминания) не снимаются.
///
/// На Android планирование неточное (`inexactAllowWhileIdle`): точные будильники
/// требуют `SCHEDULE_EXACT_ALARM`, который Google Play таймеру тренировок не
/// даёт. Уведомление может опоздать; на экране таймер точный всегда.
class LocalTimerNotifications implements TimerNotifications {
  LocalTimerNotifications(this._notifications);

  static const firstId = LocalNotifications.timerFirstId;
  static const maxAlerts = 20;
  static const _channelId = 'timer';
  static const _channelName = 'Timer';

  final LocalNotifications _notifications;

  FlutterLocalNotificationsPlugin get _plugin => _notifications.plugin;

  /// Плагин не поднялся — бросает, чтобы вызов ушёл в `catch` и в лог.
  Future<void> _ensureInitialized() async {
    if (!await _notifications.ensureInitialized()) {
      throw StateError('Local notifications are not initialized');
    }
  }

  @override
  Future<void> requestPermission() async {
    try {
      await _ensureInitialized();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, sound: true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } on Object catch (e, st) {
      AppLogger.error('Timer notification permission failed', e, st);
    }
  }

  @override
  Future<void> schedule(List<TimerAlert> alerts) async {
    try {
      await cancelAll();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );
      final now = DateTime.now();
      var id = firstId;
      for (final alert in alerts.take(maxAlerts)) {
        if (!alert.at.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: id++,
          title: alert.title,
          body: alert.body.isEmpty ? null : alert.body,
          scheduledDate: tz.TZDateTime.from(alert.at.toUtc(), tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on Object catch (e, st) {
      // Потерянное уведомление не должно ломать сам таймер.
      AppLogger.error('Timer notifications not scheduled', e, st);
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _ensureInitialized();
      for (var i = 0; i < maxAlerts; i++) {
        await _plugin.cancel(id: firstId + i);
      }
    } on Object catch (e, st) {
      AppLogger.error('Timer notifications not cancelled', e, st);
    }
  }
}
