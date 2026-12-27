import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/completions_by_day.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/sticker_map.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_state.dart';

/// Полоса недели «Сегодня»: отметки (BE-10.1) и стикеры (BE-6.2) за неделю,
/// независимо друг от друга (MOB-7.2). Свайп — прошлые недели; вперёд дальше
/// текущей не листаем.
class WeekStripCubit extends Cubit<WeekStripState> {
  WeekStripCubit({
    required CompletionsRepository completions,
    required StickersRepository stickers,
    DateTime Function()? now,
  }) : _completions = completions,
       _stickers = stickers,
       _now = now ?? DateTime.now,
       super(_initial((now ?? DateTime.now)())) {
    _subscription = _stickers.changes.listen((change) {
      if (isClosed) return;
      emit(state.copyWith(stickers: StickerMap.apply(state.stickers, change)));
    });
  }

  static WeekStripState _initial(DateTime now) {
    final today = CalendarDate.dateOnly(now);
    return WeekStripState(today: today, weekStart: CalendarDate.weekStart(today));
  }

  /// Сколько недель назад можно листать.
  static const maxWeeksBack = 52;

  final CompletionsRepository _completions;
  final StickersRepository _stickers;
  final DateTime Function() _now;
  late final StreamSubscription<Object?> _subscription;

  Future<void> load({bool force = false}) => _loadWeek(state.weekStart, force);

  /// Pull-to-refresh: «сегодня» могло смениться, пока экран был открыт.
  /// [silent] — обновление само по себе: без скелетона и без ошибки в чипе.
  Future<void> refresh({bool silent = false}) {
    final today = CalendarDate.dateOnly(_now());
    if (today != state.today) emit(state.copyWith(today: today));
    return _loadWeek(state.weekStart, true, silent: silent);
  }

  /// Неделя [weeksBack] назад от текущей (страница полосы).
  Future<void> showWeek(int weeksBack) {
    final start = CalendarDate.addDays(
      state.currentWeekStart,
      -7 * weeksBack.clamp(0, maxWeeksBack),
    );
    if (start == state.weekStart) return Future.value();
    return _loadWeek(start, false);
  }

  Future<void> _loadWeek(
    DateTime start,
    bool force, {
    bool silent = false,
  }) async {
    if (!silent) {
      emit(
        state.copyWith(
          weekStart: start,
          status: LoadStatus.loading,
          stickersStatus: LoadStatus.loading,
        ),
      );
    }
    final end = CalendarDate.addDays(start, 7);
    await Future.wait([
      _loadCompletions(start, end, force, silent),
      _loadStickers(start, CalendarDate.addDays(start, 6), silent),
    ]);
  }

  Future<void> _loadCompletions(
    DateTime from,
    DateTime to,
    bool force,
    bool silent,
  ) async {
    try {
      final items = await _completions.range(from: from, to: to, force: force);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.weekStart == from ? LoadStatus.loaded : null,
          completionsByDay: CompletionsByDay.merge(
            state.completionsByDay,
            items,
            from: from,
            to: to,
          ),
        ),
      );
    } on CompletionsFailure {
      if (isClosed || silent || state.weekStart != from) return;
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  Future<void> _loadStickers(DateTime from, DateTime to, bool silent) async {
    try {
      final items = await _stickers.range(from: from, to: to);
      if (isClosed) return;
      emit(
        state.copyWith(
          stickersStatus: state.weekStart == from ? LoadStatus.loaded : null,
          stickers: StickerMap.merge(state.stickers, items, from: from, to: to),
        ),
      );
    } on StickerFailure {
      if (isClosed || silent || state.weekStart != from) return;
      emit(state.copyWith(stickersStatus: LoadStatus.failure));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
