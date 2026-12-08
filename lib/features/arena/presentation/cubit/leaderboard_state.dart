import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

sealed class LeaderboardState extends Equatable {
  const LeaderboardState();

  @override
  List<Object?> get props => [];
}

class LeaderboardLoading extends LeaderboardState {
  const LeaderboardLoading();
}

/// Рейтинг получен. [notice] — разовое событие для уведомления (ошибка 🔥,
/// жалоба отправлена); каждый раз новый объект, чтобы `listener` сработал.
class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded(this.leaderboard, {this.notice});

  final Leaderboard leaderboard;
  final LeaderboardNotice? notice;

  @override
  List<Object?> get props => [leaderboard, notice];
}

/// Загрузка не удалась. `ArenaNotFoundFailure` — «Тренер выключил комплекс».
class LeaderboardFailed extends LeaderboardState {
  const LeaderboardFailed(this.failure);

  final ArenaFailure failure;

  @override
  List<Object?> get props => [failure];
}

sealed class LeaderboardNotice {
  const LeaderboardNotice();
}

final class LeaderboardActionFailed extends LeaderboardNotice {
  const LeaderboardActionFailed(this.failure);

  final ArenaFailure failure;
}

final class LeaderboardReportSent extends LeaderboardNotice {
  const LeaderboardReportSent();
}
