import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';

/// Разовое событие для уведомления (`listenWhen` по [HealthState.noticeCount]).
enum HealthNotice { failure, deleted }

/// Действие, на время которого кнопки Health недоступны.
enum HealthAction { connecting, disconnecting, deleting }

class HealthState extends Equatable {
  const HealthState({
    required this.connected,
    required this.stepsGoal,
    this.lastSyncAt,
    this.today,
    this.todayFailed = false,
    this.syncing = false,
    this.syncFailed = false,
    this.action,
    this.notice,
    this.failure,
    this.noticeCount = 0,
  });

  final bool connected;
  final int stepsGoal;
  final DateTime? lastSyncAt;

  /// Сегодня прямо с телефона; `null` — ещё не прочитано.
  final HealthDay? today;
  final bool todayFailed;
  final bool syncing;
  final bool syncFailed;
  final HealthAction? action;
  final HealthNotice? notice;

  /// Ошибка к [HealthNotice.failure].
  final HealthFailure? failure;

  /// Растёт с каждым событием: одинаковые подряд тоже показываются.
  final int noticeCount;

  HealthState copyWith({
    bool? connected,
    int? stepsGoal,
    DateTime? Function()? lastSyncAt,
    HealthDay? Function()? today,
    bool? todayFailed,
    bool? syncing,
    bool? syncFailed,
    HealthAction? Function()? action,
    HealthNotice? notice,
    HealthFailure? failure,
  }) => HealthState(
    connected: connected ?? this.connected,
    stepsGoal: stepsGoal ?? this.stepsGoal,
    lastSyncAt: lastSyncAt == null ? this.lastSyncAt : lastSyncAt(),
    today: today == null ? this.today : today(),
    todayFailed: todayFailed ?? this.todayFailed,
    syncing: syncing ?? this.syncing,
    syncFailed: syncFailed ?? this.syncFailed,
    action: action == null ? this.action : action(),
    notice: notice ?? this.notice,
    failure: notice == null ? this.failure : failure,
    noticeCount: notice == null ? noticeCount : noticeCount + 1,
  );

  @override
  List<Object?> get props => [
    connected,
    stepsGoal,
    lastSyncAt,
    today,
    todayFailed,
    syncing,
    syncFailed,
    action,
    notice,
    failure,
    noticeCount,
  ];
}
