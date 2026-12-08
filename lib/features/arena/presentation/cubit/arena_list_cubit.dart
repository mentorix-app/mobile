import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';

/// Табло Арены (S-15, MOB-1.7). Фильтр по программе — на клиенте: чипы строятся
/// по всем Аренам, и переключение не ходит в сеть.
class ArenaListCubit extends Cubit<ArenaListState> {
  ArenaListCubit(this._repository, this._seen)
    : super(const ArenaListLoading());

  final ArenaRepository _repository;
  final ArenaSeenRepository _seen;

  Future<void> load() async {
    emit(const ArenaListLoading());
    await _fetch();
  }

  Future<void> refresh() async {
    final current = state;
    if (current is! ArenaListLoaded) return load();
    emit(_build(current.all, programId: current.programId));
    await _fetch(previous: current);
  }

  /// `null` — «Все».
  void selectProgram(String? programId) {
    final current = state;
    if (current is! ArenaListLoaded) return;
    emit(_build(current.all, programId: programId));
  }

  Future<void> _fetch({ArenaListLoaded? previous}) async {
    try {
      final summaries = await _repository.leaderboards();
      if (isClosed) return;
      final seen = _seen.readAll();
      final items = [
        for (final summary in summaries)
          ArenaBoardItem(
            summary: summary,
            change: summary.isOpen
                ? ArenaChange.between(
                    seen: seen[summary.leaderboardId],
                    rank: summary.myRank,
                    reactions: summary.myReactionsCount,
                  )
                : ArenaChange.none,
          ),
      ];
      emit(_build(items, programId: previous?.programId));
    } on ArenaFailure catch (failure) {
      if (isClosed) return;
      emit(
        previous == null
            ? ArenaListFailed(failure)
            : ArenaListLoaded(
                all: previous.all,
                items: previous.items,
                programs: previous.programs,
                programId: previous.programId,
                refreshFailure: failure,
              ),
      );
    }
  }

  static ArenaListLoaded _build(
    List<ArenaBoardItem> all, {
    String? programId,
  }) {
    final programs = <String, ArenaProgramOption>{};
    for (final ArenaBoardItem(:summary) in all) {
      programs.putIfAbsent(
        summary.day.programId,
        () => ArenaProgramOption(
          programId: summary.day.programId,
          name: summary.day.programName,
          nameRu: summary.day.programNameRu,
        ),
      );
    }
    final selected = programs.containsKey(programId) ? programId : null;
    final filtered = [
      for (final item in all)
        if (selected == null || item.summary.day.programId == selected) item,
    ];
    // Сверху — где что-то изменилось; внутри групп порядок сервера.
    final changed = [for (final i in filtered) if (i.change.hasChange) i];
    final rest = [for (final i in filtered) if (!i.change.hasChange) i];
    return ArenaListLoaded(
      all: all,
      items: [...changed, ...rest],
      programs: programs.values.toList(),
      programId: selected,
    );
  }
}

/// Есть ли в табло, что показать бейджем вкладки (MOB-3.6).
extension ArenaListBadge on ArenaListState {
  bool get hasNews => switch (this) {
    ArenaListLoaded(:final all) => all.any((i) => i.change.hasChange),
    _ => false,
  };
}

