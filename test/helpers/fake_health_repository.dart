import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/entities/health_goals.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/domain/repositories/health_repository.dart';

class FakeHealthRepository implements HealthRepository {
  bool connected = false;
  List<HealthDay> days = const [];
  DateTime? syncedAt;
  int goal = HealthGoals.defaultSteps;
  HealthFailure? connectFailure;
  HealthFailure? syncFailure;
  HealthFailure? deleteFailure;
  HealthFailure? historyFailure;
  int syncCalls = 0;
  int deleteCalls = 0;

  @override
  bool get isConnected => connected;

  @override
  DateTime? get lastSyncAt => syncedAt;

  @override
  int get stepsGoal => goal;

  @override
  Future<void> setStepsGoal(int value) async => goal = value;

  @override
  Future<void> connect() async {
    if (connectFailure case final failure?) throw failure;
    connected = true;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  Future<void> deleteServerData() async {
    deleteCalls++;
    connected = false;
    if (deleteFailure case final failure?) throw failure;
    days = const [];
    syncedAt = null;
  }

  @override
  Future<void> sync() async {
    syncCalls++;
    if (syncFailure case final failure?) throw failure;
    syncedAt = DateTime.now();
  }

  @override
  Future<HealthDay> readToday() async =>
      days.lastOrNull ??
      HealthDay(date: CalendarDate.dateOnly(DateTime.now()));

  @override
  Future<List<HealthDay>> history({
    required DateTime from,
    required DateTime to,
  }) async {
    if (historyFailure case final failure?) throw failure;
    return days;
  }
}
