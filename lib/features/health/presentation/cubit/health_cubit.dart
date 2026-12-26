import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/domain/repositories/health_repository.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';

/// Подключение Health, сегодняшний день и синхронизация. Один на оболочку: на
/// него смотрят «Сегодня», «Прогресс», профиль и S-28. У онбординга — свой.
class HealthCubit extends Cubit<HealthState> {
  HealthCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(
        HealthState(
          connected: _repository.isConnected,
          stepsGoal: _repository.stepsGoal,
          lastSyncAt: _repository.lastSyncAt,
        ),
      );

  /// Возврат в приложение случается часто: чаще не синхронизируем.
  static const _freshFor = Duration(minutes: 5);

  final HealthRepository _repository;
  final DateTime Function() _now;

  /// Читает сегодня с телефона и отправляет дни на сервер. [ifStale] — только
  /// если последняя синхронизация была давно. Ошибки — в состоянии, без
  /// уведомления: пользователь этого не запрашивал.
  Future<void> refresh({bool ifStale = false}) async {
    if (!state.connected || state.action != null) return;
    await _readToday();
    if (isClosed || !state.connected) return;
    final last = state.lastSyncAt;
    final fresh =
        last != null &&
        !state.syncFailed &&
        _now().difference(last).abs() < _freshFor;
    if (ifStale && fresh) return;
    await _sync();
  }

  /// `true` — подключено. Первая синхронизация идёт уже после ответа.
  Future<bool> connect() async {
    if (state.action != null) return false;
    emit(state.copyWith(action: () => HealthAction.connecting));
    try {
      await _repository.connect();
      if (isClosed) return true;
      emit(state.copyWith(connected: true, action: () => null));
      return true;
    } on HealthFailure catch (failure) {
      _fail(failure);
      return false;
    }
  }

  Future<void> disconnect() async {
    if (state.action != null) return;
    emit(state.copyWith(action: () => HealthAction.disconnecting));
    await _repository.disconnect();
    if (isClosed) return;
    emit(_disconnected());
  }

  Future<void> deleteServerData() async {
    if (state.action != null) return;
    emit(state.copyWith(action: () => HealthAction.deleting));
    try {
      await _repository.deleteServerData();
      if (isClosed) return;
      emit(_disconnected().copyWith(notice: HealthNotice.deleted));
    } on HealthFailure catch (failure) {
      if (isClosed) return;
      // Синхронизация уже остановлена, удаление можно повторить.
      emit(
        _disconnected().copyWith(
          notice: HealthNotice.failure,
          failure: failure,
        ),
      );
    }
  }

  Future<void> setStepsGoal(int value) async {
    await _repository.setStepsGoal(value);
    if (isClosed) return;
    emit(state.copyWith(stepsGoal: value));
  }

  HealthState _disconnected() => state.copyWith(
    connected: false,
    lastSyncAt: () => _repository.lastSyncAt,
    today: () => null,
    todayFailed: false,
    syncing: false,
    syncFailed: false,
    action: () => null,
  );

  Future<void> _readToday() async {
    try {
      final day = await _repository.readToday();
      if (isClosed || !state.connected) return;
      emit(state.copyWith(today: () => day, todayFailed: false));
    } on HealthFailure {
      if (isClosed || !state.connected) return;
      emit(state.copyWith(todayFailed: true));
    }
  }

  Future<void> _sync() async {
    emit(state.copyWith(syncing: true));
    var failed = false;
    try {
      await _repository.sync();
    } on HealthFailure {
      failed = true;
    }
    if (isClosed || !state.connected) return;
    emit(
      state.copyWith(
        syncing: false,
        syncFailed: failed,
        lastSyncAt: () => _repository.lastSyncAt,
      ),
    );
  }

  void _fail(HealthFailure failure) {
    if (isClosed) return;
    emit(
      state.copyWith(
        action: () => null,
        notice: HealthNotice.failure,
        failure: failure,
      ),
    );
  }
}
