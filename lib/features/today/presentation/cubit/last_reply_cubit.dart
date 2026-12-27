import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';

/// «Последний ответ тренера» (F7): отметки за 30 дней, самая свежая с ответом.
/// `data == null` после загрузки — ответов нет, блок скрыт.
class LastReplyCubit extends Cubit<TodayBlockState<DayCompletion?>> {
  LastReplyCubit({
    required CompletionsRepository completions,
    DateTime Function()? now,
  }) : _completions = completions,
       _now = now ?? DateTime.now,
       super(const TodayBlockState());

  static const days = 30;

  final CompletionsRepository _completions;
  final DateTime Function() _now;

  /// [silent] — обновление само по себе: ошибка не меняет показанное.
  Future<void> load({bool force = false, bool silent = false}) async {
    emit(state.loading());
    final today = CalendarDate.dateOnly(_now());
    try {
      final items = await _completions.range(
        from: CalendarDate.addDays(today, -days + 1),
        to: CalendarDate.addDays(today, 1),
        force: force,
      );
      if (isClosed) return;
      emit(state.loaded(latestReply(items)));
    } on CompletionsFailure catch (failure) {
      if (isClosed || (silent && state.status == LoadStatus.loaded)) return;
      emit(state.failed(failure));
    }
  }

  static DayCompletion? latestReply(List<DayCompletion> items) {
    DayCompletion? best;
    DateTime at(DayCompletion c) =>
        c.trainerComment?.createdAt ?? c.completedAt;
    for (final item in items) {
      if (item.trainerComment == null) continue;
      if (best == null || at(item).isAfter(at(best))) best = item;
    }
    return best;
  }
}
