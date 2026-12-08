import 'package:mentorix_app/features/timer/domain/clock.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:mentorix_app/features/timer/domain/timer_session.dart';
import 'package:mentorix_app/features/timer/domain/timer_store.dart';

class FakeClock implements Clock {
  FakeClock([DateTime? start]) : _now = start ?? DateTime(2026, 12, 8, 10);

  DateTime _now;

  void advance(Duration duration) => _now = _now.add(duration);

  @override
  DateTime now() => _now;
}

class FakeTimerStore implements TimerStore {
  TimerSession? session;

  @override
  int? countdownSec;

  @override
  bool muted = false;

  @override
  int? restSec;

  @override
  TimerSession? loadSession() => session;

  @override
  Future<void> saveSession(TimerSession value) async => session = value;

  @override
  Future<void> clearSession() async => session = null;

  @override
  Future<void> setCountdownSec(int value) async => countdownSec = value;

  @override
  Future<void> setMuted(bool value) async => muted = value;

  @override
  Future<void> setRestSec(int value) async => restSec = value;
}

class FakeTimerFeedback implements TimerFeedback {
  final events = <String>[];

  @override
  Future<void> start({required bool sound}) async => events.add('start');

  @override
  Future<void> phaseChange({required bool sound}) async => events.add('phase');

  @override
  Future<void> tick({required bool sound}) async => events.add('tick');

  @override
  Future<void> end({required bool sound}) async => events.add('end');
}

class FakeScreenAwake implements ScreenAwake {
  bool enabled = false;

  @override
  Future<void> enable() async => enabled = true;

  @override
  Future<void> disable() async => enabled = false;
}

class FakeTimerNotifications implements TimerNotifications {
  List<TimerAlert> scheduled = [];
  int permissionRequests = 0;

  @override
  Future<void> requestPermission() async => permissionRequests++;

  @override
  Future<void> schedule(List<TimerAlert> alerts) async => scheduled = alerts;

  @override
  Future<void> cancelAll() async => scheduled = [];
}
