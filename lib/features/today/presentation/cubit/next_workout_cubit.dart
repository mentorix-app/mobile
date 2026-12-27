import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/domain/repositories/next_workout_source.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';

/// «Следующая тренировка» (F7): карусель по тренерам. Считается при каждом
/// открытии и обновлении — напоминание ведёт сюда, а не в конкретный день.
class NextWorkoutCubit extends Cubit<TodayBlockState<List<NextWorkout>>> {
  NextWorkoutCubit({
    required NextWorkoutSource source,
    Future<void> Function({required bool hasProgram})? onProgramsResolved,
  }) : _source = source,
       _onProgramsResolved = onProgramsResolved,
       super(const TodayBlockState());

  final NextWorkoutSource _source;

  /// Напоминания без тренеров с программой не показываются (F3).
  final Future<void> Function({required bool hasProgram})? _onProgramsResolved;

  /// [silent] — обновление само по себе: ошибка не меняет показанное.
  Future<void> load({bool silent = false}) async {
    emit(state.loading());
    try {
      final items = await _source.load();
      if (isClosed) return;
      emit(state.loaded(items));
      await _onProgramsResolved?.call(
        hasProgram: items.any((item) => item.hasProgram),
      );
    } on TodayFailure catch (failure) {
      if (isClosed || (silent && state.status == LoadStatus.loaded)) return;
      emit(state.failed(failure));
    }
  }
}
