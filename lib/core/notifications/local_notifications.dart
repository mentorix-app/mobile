import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Один `FlutterLocalNotificationsPlugin` на приложение и одна его
/// инициализация — для напоминаний (F3) и таймера (F2).
///
/// Инициализировать нужно один раз: `initializeTimeZones()` сбрасывает
/// `tz.local` в UTC, и вторая инициализация из другой фичи сдвинула бы
/// еженедельные напоминания на смещение пояса. [ensureInitialized] можно
/// вызывать сколько угодно: работа делается один раз, после ошибки — заново.
///
/// Разрешение здесь **не** спрашивается (CLAUDE.md, раздел 9).
///
/// Диапазоны id не пересекаются: отмена в одной фиче не снимает уведомления
/// другой.
class LocalNotifications {
  LocalNotifications([FlutterLocalNotificationsPlugin? plugin])
    : plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin plugin;

  /// Напоминания: [reminderFirstId]…+6, по одному на день недели. Не менять:
  /// они повторяются и живут на устройстве между запусками.
  static const reminderFirstId = 7100;

  /// Таймер: [timerFirstId]…+19.
  static const timerFirstId = 7200;

  Future<bool>? _initializing;

  /// `true` — плагин готов. Ошибка логируется, следующий вызов пробует снова.
  Future<bool> ensureInitialized() async {
    final ready = await (_initializing ??= _initialize());
    if (!ready) _initializing = null;
    return ready;
  }

  Future<bool> _initialize() async {
    try {
      tz_data.initializeTimeZones();
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      return true;
    } on Object catch (e, st) {
      AppLogger.error('Local notifications init failed', e, st);
      return false;
    }
  }
}
