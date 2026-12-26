import 'package:equatable/equatable.dart';

/// Куда ведёт нажатие на push.
///
/// `route` приходит извне, поэтому открываются только маршруты из списка ниже:
/// `/trainers/<uuid>`, `/completions/<uuid>` и `/arena/<uuid>`. Всё остальное (другой путь, схема,
/// хост, параметры, не UUID) — `null`, приложение просто открывается.
sealed class PushTarget extends Equatable {
  const PushTarget();

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  static PushTarget? parse(String route) {
    final parts = route.split('/');
    if (parts.length != 3 || parts.first.isNotEmpty) return null;
    final id = parts[2];
    if (!_uuid.hasMatch(id)) return null;

    return switch (parts[1]) {
      'trainers' => PushProgramTarget(id),
      'completions' => PushCompletionTarget(id),
      'arena' => PushArenaTarget(id),
      _ => null,
    };
  }
}

/// `program_assigned`, `program_synced` — программа у тренера.
final class PushProgramTarget extends PushTarget {
  const PushProgramTarget(this.trainerId);

  final String trainerId;

  @override
  List<Object?> get props => [trainerId];
}

/// `trainer_reply` — отметка с ответом тренера.
final class PushCompletionTarget extends PushTarget {
  const PushCompletionTarget(this.completionId);

  final String completionId;

  @override
  List<Object?> get props => [completionId];
}

/// `leaderboard_new`, `leaderboard_overtaken`, `leaderboard_reactions` — рейтинг.
final class PushArenaTarget extends PushTarget {
  const PushArenaTarget(this.leaderboardId);

  final String leaderboardId;

  @override
  List<Object?> get props => [leaderboardId];
}
