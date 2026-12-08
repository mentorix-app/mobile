import 'dart:convert';

import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/timer/domain/timer_session.dart';
import 'package:mentorix_app/features/timer/domain/timer_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [TimerStore] на `shared_preferences`: незашифрованные, но секретов тут нет.
class SharedPrefsTimerStore implements TimerStore {
  SharedPrefsTimerStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  TimerSession? loadSession() {
    final raw = _prefs.getString(StorageKeys.timerSession);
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
      _prefs.setString(StorageKeys.timerSession, jsonEncode(session.toJson()));

  @override
  Future<void> clearSession() => _prefs.remove(StorageKeys.timerSession);

  @override
  int? get countdownSec => _prefs.getInt(StorageKeys.timerCountdownSec);

  @override
  Future<void> setCountdownSec(int value) =>
      _prefs.setInt(StorageKeys.timerCountdownSec, value);

  @override
  bool get muted => _prefs.getBool(StorageKeys.timerMuted) ?? false;

  @override
  Future<void> setMuted(bool value) => _prefs.setBool(StorageKeys.timerMuted, value);

  @override
  int? get restSec => _prefs.getInt(StorageKeys.timerRestSec);

  @override
  Future<void> setRestSec(int value) =>
      _prefs.setInt(StorageKeys.timerRestSec, value);
}
