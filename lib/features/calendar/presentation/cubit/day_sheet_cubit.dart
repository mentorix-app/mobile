import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/day_sheet_state.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';

/// Лист дня S-32 (MOB-10.4): открывается на дату (полоса недели, календарь) или
/// на отметку (push «Тренер ответил», `/completions/:completionId`).
class DaySheetCubit extends Cubit<DaySheetState> {
  DaySheetCubit({
    required CompletionsRepository completions,
    required StickersRepository stickers,
  }) : _completions = completions,
       _stickers = stickers,
       super(const DaySheetState()) {
    _subscription = _stickers.changes.listen((change) {
      if (isClosed || state.date != change.date) return;
      final sticker = change.sticker;
      emit(
        state.copyWith(
          status: state.status,
          failure: state.failure,
          stickerStatus: LoadStatus.loaded,
          sticker: sticker,
          clearSticker: sticker == null,
        ),
      );
    });
  }

  final CompletionsRepository _completions;
  final StickersRepository _stickers;
  late final StreamSubscription<Object?> _subscription;

  /// Лист на дату [date].
  Future<void> openDay(DateTime date, {bool force = false}) async {
    final day = CalendarDate.dateOnly(date);
    final cachedCompletions = force ? null : _completions.cachedDay(day);
    final cachedSticker = force ? null : _stickers.cachedDay(day);
    if (cachedCompletions != null && cachedSticker != null) {
      // Данные дня уже есть в кэше месяца: лист сразу полный, без загрузки.
      emit(
        DaySheetState(
          date: day,
          status: LoadStatus.loaded,
          completions: cachedCompletions,
          stickerStatus: LoadStatus.loaded,
          sticker: cachedSticker.sticker,
        ),
      );
      return;
    }
    emit(
      DaySheetState(
        date: day,
        // Тот же день при обновлении: старое содержимое остаётся до ответа.
        completions: state.date == day ? state.completions : const [],
        sticker: state.date == day ? state.sticker : null,
      ),
    );
    await Future.wait([_loadCompletions(day, force), _loadSticker(day)]);
  }

  /// Лист на отметку из push: сначала отметка, потом весь её день. Мимо кэша
  /// месяца: ответа тренера, о котором сообщил push, в нём ещё нет.
  Future<void> openCompletion(String completionId) async {
    emit(const DaySheetState());
    try {
      final completion = await _completions.byId(completionId);
      if (isClosed) return;
      await openDay(completion.completedAt.toLocal(), force: true);
    } on CompletionsFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: failure,
          stickerStatus: LoadStatus.loaded,
        ),
      );
    }
  }

  Future<void> refresh() async {
    final date = state.date;
    if (date != null) await openDay(date, force: true);
  }

  Future<void> _loadCompletions(DateTime day, bool force) async {
    try {
      final items = await _completions.range(
        from: day,
        to: CalendarDate.addDays(day, 1),
        force: force,
      );
      if (isClosed || state.date != day) return;
      emit(state.copyWith(status: LoadStatus.loaded, completions: items));
    } on CompletionsFailure catch (failure) {
      if (isClosed || state.date != day) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _loadSticker(DateTime day) async {
    try {
      final items = await _stickers.range(from: day, to: day);
      if (isClosed || state.date != day) return;
      final sticker = items.isEmpty ? null : items.first;
      emit(
        state.copyWith(
          status: state.status,
          failure: state.failure,
          stickerStatus: LoadStatus.loaded,
          sticker: sticker,
          clearSticker: sticker == null,
        ),
      );
    } on StickerFailure {
      if (isClosed || state.date != day) return;
      emit(
        state.copyWith(
          status: state.status,
          failure: state.failure,
          stickerStatus: LoadStatus.failure,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
