import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/entities/health_stats.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/domain/repositories/health_repository.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';

/// История Health с сервера: «Прогресс → Здоровье» (S-21) и список «Что читаем»
/// на S-28.
class HealthStatsCubit extends Cubit<HealthStatsState> {
  HealthStatsCubit(
    this._repository, {
    HealthPeriod period = HealthPeriod.week,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(HealthStatsLoading(period));

  final HealthRepository _repository;
  final DateTime Function() _now;

  /// Ответ на прежний период после переключения не нужен.
  int _request = 0;

  Future<void> select(HealthPeriod period) async {
    if (period == state.period) return;
    emit(HealthStatsLoading(period));
    await load();
  }

  /// Уже показанные данные остаются на экране, пока идёт запрос; ошибка их не
  /// стирает, а возвращается вызвавшему (pull-to-refresh скажет о ней).
  Future<HealthFailure?> load() async {
    final request = ++_request;
    final period = state.period;
    if (state is HealthStatsFailed) emit(HealthStatsLoading(period));
    final to = CalendarDate.dateOnly(_now());
    final from = CalendarDate.addDays(to, 1 - period.days);
    try {
      final items = await _repository.history(from: from, to: to);
      if (isClosed || request != _request) return null;
      final byDate = {for (final day in items) day.date: day};
      emit(
        HealthStatsLoaded(
          period,
          HealthStats([
            for (var i = 0; i < period.days; i++)
              byDate[CalendarDate.addDays(from, i)] ??
                  HealthDay(date: CalendarDate.addDays(from, i)),
          ]),
        ),
      );
    } on HealthFailure catch (failure) {
      if (isClosed || request != _request) return null;
      if (state is HealthStatsLoaded) return failure;
      emit(HealthStatsFailed(period, failure));
    }
    return null;
  }
}
