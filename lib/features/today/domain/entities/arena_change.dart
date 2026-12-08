import 'package:equatable/equatable.dart';

/// Изменение в Арене с прошлого просмотра (F7, D-22): место и 🔥.
class ArenaChange extends Equatable {
  const ArenaChange({
    required this.leaderboardId,
    required this.title,
    this.rank,
    this.participantsCount,
    this.rankDelta = 0,
    this.newReactions = 0,
  });

  final String leaderboardId;
  final String title;
  final int? rank;
  final int? participantsCount;

  /// Больше нуля — поднялся, меньше — опустился («↓1»).
  final int rankDelta;
  final int newReactions;

  @override
  List<Object?> get props => [
    leaderboardId,
    title,
    rank,
    participantsCount,
    rankDelta,
    newReactions,
  ];
}
