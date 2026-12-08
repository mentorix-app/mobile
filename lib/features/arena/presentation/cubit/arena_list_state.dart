import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

/// Карточка табло: Арена и изменение с прошлого просмотра (D-22).
class ArenaBoardItem extends Equatable {
  const ArenaBoardItem({required this.summary, this.change = ArenaChange.none});

  final LeaderboardSummary summary;
  final ArenaChange change;

  @override
  List<Object?> get props => [summary, change.rankDelta, change.newReactions];
}

sealed class ArenaListState extends Equatable {
  const ArenaListState();

  @override
  List<Object?> get props => [];
}

/// Первая загрузка: скелетон.
class ArenaListLoading extends ArenaListState {
  const ArenaListLoading();
}

/// Табло получено. [items] — уже отфильтрованы по [programId] и отсортированы:
/// сверху — где что-то изменилось. [programs] — фильтр: id и названия программ
/// по всем Аренам. [refreshFailure] — обновление не удалось, список остаётся.
class ArenaListLoaded extends ArenaListState {
  const ArenaListLoaded({
    required this.all,
    required this.items,
    required this.programs,
    this.programId,
    this.refreshFailure,
  });

  final List<ArenaBoardItem> all;
  final List<ArenaBoardItem> items;
  final List<ArenaProgramOption> programs;
  final String? programId;
  final ArenaFailure? refreshFailure;

  @override
  List<Object?> get props => [all, items, programs, programId, refreshFailure];
}

class ArenaListFailed extends ArenaListState {
  const ArenaListFailed(this.failure);

  final ArenaFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Чип фильтра «по программе».
class ArenaProgramOption extends Equatable {
  const ArenaProgramOption({
    required this.programId,
    required this.name,
    required this.nameRu,
  });

  final String programId;
  final String name;
  final String? nameRu;

  String nameFor(String languageCode) =>
      languageCode == 'ru' && nameRu != null ? nameRu! : name;

  @override
  List<Object?> get props => [programId, name, nameRu];
}
