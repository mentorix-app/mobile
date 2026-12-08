import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

/// Отправка результата (S-17). Черновик формы живёт в листе (`ValueNotifier`),
/// здесь — только ход запроса.
sealed class LeaderboardResultState extends Equatable {
  const LeaderboardResultState();

  @override
  List<Object?> get props => [];
}

class LeaderboardResultIdle extends LeaderboardResultState {
  const LeaderboardResultIdle();
}

class LeaderboardResultSending extends LeaderboardResultState {
  const LeaderboardResultSending();
}

class LeaderboardResultSubmitted extends LeaderboardResultState {
  const LeaderboardResultSubmitted(this.outcome);

  final SubmitResultOutcome outcome;

  @override
  List<Object?> get props => [outcome];
}

class LeaderboardResultDeleted extends LeaderboardResultState {
  const LeaderboardResultDeleted();
}

/// Не удалось; введённое значение остаётся в форме.
class LeaderboardResultFailed extends LeaderboardResultState {
  const LeaderboardResultFailed(this.failure);

  final ArenaFailure failure;

  @override
  List<Object?> get props => [failure];
}
