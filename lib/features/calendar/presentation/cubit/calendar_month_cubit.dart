import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/completions_by_day.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_state.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/sticker_map.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';

/// Календарь месяца S-19 (MOB-10.3). Подход — `HistoryCalendarCubit` Addicted
/// Gym: ответ старого месяца после быстрого листания отбрасывается
/// (`state.month != target`). Стикеры — второй запрос; его ошибка календарь не
/// ломает: дни остаются без эмодзи.
class CalendarMonthCubit extends Cubit<CalendarMonthState> {
  CalendarMonthCubit({
    required CompletionsRepository completions,
    required StickersRepository stickers,
    DateTime Function()? now,
  }) : _completions = completions,
       _stickers = stickers,
       _now = now ?? DateTime.now,
       super(
         CalendarMonthState(
           month: CalendarDate.monthStart((now ?? DateTime.now)()),
           today: CalendarDate.dateOnly((now ?? DateTime.now)()),
         ),
       ) {
    _subscription = _stickers.changes.listen((change) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.status,
          failure: state.failure,
          stickers: StickerMap.apply(state.stickers, change),
        ),
      );
    });
  }

  final CompletionsRepository _completions;
  final StickersRepository _stickers;
  final DateTime Function() _now;
  late final StreamSubscription<Object?> _subscription;

  Future<void> load({DateTime? month, bool force = false}) async {
    final target = CalendarDate.monthStart(month ?? state.month);
    final next = CalendarDate.addMonths(target, 1);
    emit(
      state.copyWith(
        month: target,
        today: CalendarDate.dateOnly(_now()),
        status: LoadStatus.loading,
        clearSelection: target != state.month,
      ),
    );

    await Future.wait([
      _loadCompletions(target, next, force),
      _loadStickers(target, next),
    ]);
  }

  /// [silent] — обновление само по себе: показанное не меняется ни на время
  /// запроса, ни при ошибке.
  Future<void> refresh({bool silent = false}) async {
    if (!silent) return load(force: true);
    final month = state.month;
    final next = CalendarDate.addMonths(month, 1);
    await Future.wait([
      _loadCompletions(month, next, true, silent: true),
      _loadStickers(month, next),
    ]);
  }

  Future<void> previous() => load(month: CalendarDate.addMonths(state.month, -1));

  Future<void> next() async {
    if (!state.canGoNext) return;
    await load(month: CalendarDate.addMonths(state.month, 1));
  }

  /// Дата из выбора даты: её месяц и сразу её день.
  Future<void> openDay(DateTime day) {
    final loading = load(month: day);
    select(day);
    return loading;
  }

  void select(DateTime day) =>
      emit(state.copyWith(status: state.status, failure: state.failure, selectedDay: CalendarDate.dateOnly(day)));

  Future<void> _loadCompletions(
    DateTime from,
    DateTime to,
    bool force, {
    bool silent = false,
  }) async {
    try {
      final items = await _completions.range(from: from, to: to, force: force);
      if (isClosed || state.month != from) return;
      emit(
        state.copyWith(
          status: LoadStatus.loaded,
          completionsByDay: CompletionsByDay.merge(
            state.completionsByDay,
            items,
            from: from,
            to: to,
          ),
        ),
      );
    } on CompletionsFailure catch (failure) {
      if (isClosed || silent || state.month != from) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _loadStickers(DateTime from, DateTime to) async {
    final last = CalendarDate.addDays(to, -1);
    try {
      final items = await _stickers.range(from: from, to: last);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.status,
          failure: state.failure,
          stickers: StickerMap.merge(state.stickers, items, from: from, to: last),
        ),
      );
    } on StickerFailure {
      // Без стикеров календарь остаётся рабочим (MOB-7.2).
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
