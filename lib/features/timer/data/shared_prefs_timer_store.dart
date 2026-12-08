import 'dart:convert';

import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/timer/data/timer_storage_keys.dart';
import 'package:mentorix_app/features/timer/domain/timer_session.dart';
import 'package:mentorix_app/features/timer/domain/timer_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [TimerStore] на `shared_preferences`: незашифрованные, но секретов тут нет.
class SharedPrefsTimerStore implements TimerStore {
  SharedPrefsTimerStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  TimerSession? loadSession() {
    final raw = _prefs.getString(TimerStorageKeys.session);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, Object?>) return TimerSession.fromJson(json);
    } on FormatException catch (e) {
      AppLogger.warning('Timer session is not valid JSON: ${e.runtimeType}');
    }
    return null;
  }

  @override
  Future<void> saveSession(TimerSession session) =>
      _prefs.setString(TimerStorageKeys.session, jsonEncode(session.toJson()));

  @override
  Future<void> clearSession() => _prefs.remove(TimerStorageKeys.session);

  @override
  int? get countdownSec => _prefs.getInt(TimerStorageKeys.countdownSec);

  @override
  Future<void> setCountdownSec(int value) =>
      _prefs.setInt(TimerStorageKeys.countdownSec, value);

  @override
  bool get muted => _prefs.getBool(TimerStorageKeys.muted) ?? false;

  @override
  Future<void> setMuted(bool value) => _prefs.setBool(TimerStorageKeys.muted, value);

  @override
  int? get restSec => _prefs.getInt(TimerStorageKeys.restSec);

  @override
  Future<void> setRestSec(int value) =>
      _prefs.setInt(TimerStorageKeys.restSec, value);
}
