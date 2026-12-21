import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/domain/repositories/auth_repository.dart';

sealed class HealthSharingState {
  const HealthSharingState();
}

final class HealthSharingLoading extends HealthSharingState {
  const HealthSharingLoading();
}

final class HealthSharingFailed extends HealthSharingState {
  const HealthSharingFailed(this.failure);
  final AuthFailure failure;
}

final class HealthSharingLoaded extends HealthSharingState {
  const HealthSharingLoaded(
    this.trainers, {
    this.pending = const {},
    this.failure,
  });
  final List<LinkedTrainer> trainers;
  final Set<String> pending;
  final AuthFailure? failure;
}

class HealthSharingCubit extends Cubit<HealthSharingState> {
  HealthSharingCubit(this._repository) : super(const HealthSharingLoading());
  final AuthRepository _repository;

  Future<void> load() async {
    emit(const HealthSharingLoading());
    try {
      final trainers = await _repository.getTrainers();
      if (isClosed) return;
      emit(HealthSharingLoaded(trainers));
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(HealthSharingFailed(failure));
    }
  }

  Future<void> toggle(String trainerId, bool value) async {
    final current = state;
    if (current is! HealthSharingLoaded || current.pending.contains(trainerId)) {
      return;
    }
    final trainer = current.trainers
        .where((item) => item.trainerId == trainerId)
        .firstOrNull;
    if (trainer == null || trainer.sharesHealth == value) return;
    emit(
      HealthSharingLoaded(
        _replace(current.trainers, trainerId, value),
        pending: {...current.pending, trainerId},
      ),
    );
    try {
      final accepted = await _repository.updateTrainerSharing(trainerId, value);
      _finish(trainerId, accepted);
    } on AuthFailure catch (failure) {
      _finish(trainerId, trainer.sharesHealth, failure: failure);
    }
  }

  void _finish(String trainerId, bool value, {AuthFailure? failure}) {
    if (isClosed) return;
    final latest = state;
    if (latest is! HealthSharingLoaded || !latest.pending.contains(trainerId)) {
      return;
    }
    emit(
      HealthSharingLoaded(
        _replace(latest.trainers, trainerId, value),
        pending: {...latest.pending}..remove(trainerId),
        failure: failure,
      ),
    );
  }

  List<LinkedTrainer> _replace(
    List<LinkedTrainer> trainers,
    String id,
    bool value,
  ) => [
    for (final trainer in trainers)
      if (trainer.trainerId == id) trainer.withSharing(value) else trainer,
  ];
}
