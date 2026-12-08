import 'package:equatable/equatable.dart';

/// Арена у блока (`leaderboard` в ответе программы, BE-0.2). У блока без Арены —
/// `null`: Арена выключена или блок скрыт.
///
/// [scoreType] хранится ключом API (`time`, `rounds_reps`, `reps`, `load_kg`,
/// `distance_m`, `calories`): разбирает и форматирует его фича Арены
/// (`lib/features/arena`), здесь он только передаётся дальше.
class BlockLeaderboard extends Equatable {
  const BlockLeaderboard({
    required this.leaderboardId,
    this.title = '',
    this.scoreType = '',
  });

  final String leaderboardId;

  /// Название комплекса («Fran»); может быть пустым — тогда подпись по типу блока.
  final String title;

  /// Ключ `score_type`; пустая строка — сервер не прислал.
  final String scoreType;

  @override
  List<Object?> get props => [leaderboardId, title, scoreType];
}
