import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/data/datasources/health_device_source.dart';
import 'package:mentorix_app/features/health/data/datasources/health_remote_data_source.dart';
import 'package:mentorix_app/features/health/data/models/health_range_request.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/entities/health_goals.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/domain/repositories/health_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl({
    required HealthDeviceSource device,
    required HealthRemoteDataSource remote,
    required SharedPreferences prefs,
    required String? Function() userId,
    DateTime Function()? now,
  }) : _device = device,
       _remote = remote,
       _prefs = prefs,
       _userId = userId,
       _now = now ?? DateTime.now;

  static const _firstSyncDays = 30;

  /// Данные с часов приходят с опозданием.
  static const _overlapDays = 2;

  /// Раньше сервер дни не принимает (366 дней до его даты).
  static const _maxDaysBack = 365;

  final HealthDeviceSource _device;
  final HealthRemoteDataSource _remote;
  final SharedPreferences _prefs;

  /// Кто вошёл: подключение у каждого аккаунта своё, чужие данные в него не
  /// уходят.
  final String? Function() _userId;
  final DateTime Function() _now;

  Future<void>? _running;

  @override
  bool get isConnected => switch (_userId()) {
    final id? => _prefs.getBool(StorageKeys.healthConnected(id)) ?? false,
    null => false,
  };

  @override
  DateTime? get lastSyncAt {
    final id = _userId();
    if (id == null) return null;
    final value = _prefs.getInt(StorageKeys.healthLastSync(id));
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }

  @override
  int get stepsGoal =>
      _prefs.getInt(StorageKeys.healthStepsGoal) ?? HealthGoals.defaultSteps;

  @override
  Future<void> setStepsGoal(int value) =>
      _prefs.setInt(StorageKeys.healthStepsGoal, value);

  @override
  Future<void> connect() async {
    final id = _userId();
    if (id == null) throw const HealthSessionExpiredFailure();
    await _device.requestAccess();
    await _prefs.setBool(StorageKeys.healthConnected(id), true);
  }

  @override
  Future<void> disconnect() async {
    final id = _userId();
    if (id != null) await _prefs.remove(StorageKeys.healthConnected(id));
  }

  @override
  Future<void> deleteServerData() async {
    final id = _userId();
    await disconnect();
    try {
      await _running;
    } on HealthFailure {
      // Важно только, что она закончилась.
    }
    await _remote.deleteAll();
    // Следующее подключение снова отправит 30 дней.
    if (id != null) await _prefs.remove(StorageKeys.healthLastSync(id));
  }

  @override
  Future<void> sync() {
    final id = _userId();
    if (id == null || !isConnected) return Future.value();
    return _running ??= _sync(id).whenComplete(() => _running = null);
  }

  Future<void> _sync(String userId) async {
    final startedAt = _now();
    final today = CalendarDate.dateOnly(startedAt);
    final last = lastSyncAt;
    var from = last == null
        ? CalendarDate.addDays(today, -_firstSyncDays + 1)
        : CalendarDate.addDays(CalendarDate.dateOnly(last), -_overlapDays);
    final earliest = CalendarDate.addDays(today, -_maxDaysBack);
    if (from.isBefore(earliest)) from = earliest;
    // Часы телефона перевели назад.
    if (from.isAfter(today)) from = CalendarDate.addDays(today, -_overlapDays);

    while (!from.isAfter(today)) {
      final packetEnd = CalendarDate.addDays(
        from,
        HealthRemoteDataSource.maxDaysPerPacket - 1,
      );
      final to = packetEnd.isAfter(today) ? today : packetEnd;
      final days = await _device.readDays(from, to);
      // Пустой день стирает день на сервере. При первой синхронизации их не
      // отправляем: на новом телефоне истории нет, а на сервере она есть.
      final items = last == null
          ? [
              for (final day in days)
                if (!day.isEmpty) day,
            ]
          : days;
      if (!_mayWrite(userId)) return;
      if (items.isNotEmpty) await _remote.put(items);
      from = CalendarDate.addDays(to, 1);
    }

    if (!_mayWrite(userId)) return;
    await _prefs.setInt(
      StorageKeys.healthLastSync(userId),
      startedAt.millisecondsSinceEpoch,
    );
  }

  /// Пока читали телефон, могли отключить Health или сменить аккаунт.
  bool _mayWrite(String userId) => _userId() == userId && isConnected;

  @override
  Future<HealthDay> readToday() async {
    final today = CalendarDate.dateOnly(_now());
    final days = await _device.readDays(today, today);
    return days.lastOrNull ?? HealthDay(date: today);
  }

  @override
  Future<List<HealthDay>> history({
    required DateTime from,
    required DateTime to,
  }) => _remote.get(HealthRangeRequest(from: from, to: to));
}
