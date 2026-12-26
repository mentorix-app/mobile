import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';
import 'package:mentorix_app/features/push/domain/entities/push_device.dart';
import 'package:mentorix_app/features/push/domain/failures/push_failure.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_devices_repository.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_messaging.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';

/// Держит регистрацию телефона на сервере в согласии с сессией и разрешением на
/// уведомления. Один экземпляр на приложение, живёт до его закрытия.
///
/// * Вход, запуск (после `/auth/me`), смена пользователя или токена — `PUT`.
/// * Возврат в приложение: разрешение выключили — `DELETE`; включили — `PUT`.
///   Без изменений `PUT` повторяется не чаще [refreshInterval]: иначе приложение,
///   которое месяц не закрывали, выпало бы из push.
/// * Выход — `DELETE` **до** `/auth/logout` ([beforeLogout]).
///
/// Запросы идут строго по одному: `PUT`, начатый до выхода, не обгонит `DELETE`.
/// Ошибки только логируются и ничему не мешают.
class PushRegistrationService implements PushPermissionPrompt {
  PushRegistrationService({
    required SessionCubit session,
    required PushDevicesRepository devices,
    required PushMessaging messaging,
    required PushPermissionSource permission,
    required ReminderScheduler scheduler,
    required String appVersion,
    required String Function() languageCode,
    DateTime Function()? now,
    Duration permissionTimeout = const Duration(seconds: 5),
  }) : _session = session,
       _devices = devices,
       _messaging = messaging,
       _permission = permission,
       _scheduler = scheduler,
       _appVersion = appVersion,
       _languageCode = languageCode,
       _now = now ?? DateTime.now,
       _permissionTimeout = permissionTimeout;

  static const refreshInterval = Duration(hours: 24);

  /// Дольше выход не ждёт: сервер мог уснуть.
  static const logoutTimeout = Duration(seconds: 10);

  final SessionCubit _session;
  final PushDevicesRepository _devices;
  final PushMessaging _messaging;
  final PushPermissionSource _permission;
  final ReminderScheduler _scheduler;
  final String _appVersion;
  final String Function() _languageCode;
  final DateTime Function() _now;

  /// Служба уведомлений iOS иногда не отвечает вовсе; очередь из-за неё не стоит.
  final Duration _permissionTimeout;

  late final StreamSubscription<ApnsToken> _tokenSubscription;
  late final StreamSubscription<SessionState> _sessionSubscription;
  late final AppLifecycleListener _lifecycle;

  /// Чья сессия активна; `null` — регистрировать некого.
  String? _userId;

  /// Последняя успешная регистрация в этом запуске.
  ({PushDevice device, DateTime at})? _registered;

  Future<void> _queue = Future.value();

  void start() {
    _tokenSubscription = _messaging.tokens.listen(_onToken);
    _sessionSubscription = _session.stream.listen(_onSession);
    _lifecycle = AppLifecycleListener(onResume: sync);
    _onSession(_session.state);
  }

  Future<void> dispose() async {
    _lifecycle.dispose();
    await _tokenSubscription.cancel();
    await _sessionSubscription.cancel();
  }

  /// Сверить регистрацию с разрешением. Сам `PUT` уходит, когда придёт токен.
  Future<void> sync() => _enqueue(() async {
    if (_userId == null) return;
    if (await _isGranted()) {
      await _messaging.register();
    } else if (_devices.mayBeRegistered) {
      _registered = null;
      await _devices.unregister();
      DebugLog.write('mentorix.push', 'device removed: permission is off');
    }
  });

  /// Вызывается до `/auth/logout`: после него `DELETE` уже не авторизован.
  Future<void> beforeLogout() async {
    _userId = null;
    _registered = null;
    await _enqueue(() async {
      if (_devices.mayBeRegistered) await _devices.unregister();
    }).timeout(logoutTimeout, onTimeout: () {});
  }

  @override
  Future<bool> canAsk() async {
    try {
      return await _messaging.canAskPermission();
    } on Object catch (e, st) {
      AppLogger.error('Push permission status is not available', e, st);
      return false;
    }
  }

  @override
  Future<bool> askIfPossible() async {
    try {
      if (!await _messaging.canAskPermission()) return false;
      await _scheduler.requestPermission();
    } on Object catch (e, st) {
      AppLogger.error('Push permission request failed', e, st);
      return false;
    }
    unawaited(sync());
    return true;
  }

  void _onSession(SessionState state) {
    switch (state) {
      case SessionAuthenticated(:final profile):
        // Обновление профиля — не вход.
        if (_userId == profile.userId) return;
        _userId = profile.userId;
        _registered = null;
        sync();
      case SessionUnauthenticated():
        _userId = null;
        _registered = null;
        // Сессии нет, `DELETE` невозможен. Телефон перестаёт принимать push сам,
        // чтобы уведомления прошлого пользователя сюда не приходили.
        _enqueue(() async {
          await _devices.forget();
          await _messaging.unregister();
        });
      case SessionUnknown():
        _userId = null;
    }
  }

  Future<void> _onToken(ApnsToken token) => _enqueue(() async {
    final userId = _userId;
    if (userId == null || !await _isGranted()) return;

    final device = PushDevice(
      token: token,
      appVersion: _appVersion,
      languageCode: _languageCode(),
    );
    final last = _registered;
    if (last != null &&
        last.device == device &&
        _now().difference(last.at) < refreshInterval) {
      return;
    }

    // Пока спрашивали разрешение, пользователь мог выйти.
    if (_userId != userId) return;
    await _devices.register(device);
    if (_userId == userId) _registered = (device: device, at: _now());
    DebugLog.write('mentorix.push', 'device registered');
  });

  /// Без ответа — ошибка, а не «выключено»: иначе ушёл бы лишний `DELETE`.
  Future<bool> _isGranted() =>
      _permission.isGranted().timeout(_permissionTimeout);

  Future<void> _enqueue(Future<void> Function() job) =>
      _queue = _queue.then((_) async {
        try {
          await job();
        } on PushFailure catch (failure) {
          AppLogger.warning('Push registration: ${failure.runtimeType}');
        } on Object catch (e, st) {
          AppLogger.error('Push registration failed', e, st);
        }
      });
}
