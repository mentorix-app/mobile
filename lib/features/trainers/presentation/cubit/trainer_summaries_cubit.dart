import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_state.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_state.dart';

/// Сводки программ (BE-0.4) для тренеров, которых уже показал `TrainersCubit`.
class TrainerSummariesCubit extends Cubit<TrainerSummariesState> {
  TrainerSummariesCubit(this._repository) : super(const TrainerSummariesState());

  final TrainerSummariesRepository _repository;

  /// Первая загрузка, если список тренеров уже пришёл до открытия экрана
  /// (его кубит создаёт оболочка). Иначе сводки загрузит слушатель списка.
  Future<void> loadFrom(TrainersState trainers) async {
    if (isClosed) return;
    if (trainers is TrainersLoaded && trainers.trainers.isNotEmpty) {
      await load([for (final trainer in trainers.trainers) trainer.trainerId]);
    }
  }

  /// Загрузка для [trainerIds]. Уже показанные сводки не стираются: при
  /// pull-to-refresh карточки не мигают.
  Future<void> load(List<String> trainerIds) async {
    if (trainerIds.isEmpty) {
      emit(const TrainerSummariesState());
      return;
    }

    emit(
      TrainerSummariesState(
        summaries: state.summaries,
        loading: state.summaries.isEmpty,
      ),
    );
    try {
      final summaries = await _repository.summaries(trainerIds);
      if (isClosed) return;
      emit(TrainerSummariesState(summaries: summaries));
    } on WorkoutFailure catch (failure) {
      AppLogger.warning('trainer summaries unavailable: ${failure.runtimeType}');
      if (isClosed) return;
      emit(TrainerSummariesState(summaries: state.summaries));
    }
  }
}
