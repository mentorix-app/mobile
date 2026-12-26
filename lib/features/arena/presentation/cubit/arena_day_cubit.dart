import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_state.dart';

/// Рейтинг одного комплекса для дня (MOB-1.2): сколько закрыли, свой результат и
/// место. «Увиденным» рейтинг не отмечает — это делает S-16.
class ArenaDayCubit extends Cubit<ArenaDayState> {
  ArenaDayCubit(this._repository, this._seen, {required this.leaderboardId})
    : super(const ArenaDayLoading()) {
    _changes = _seen.changes
        .where((id) => id == leaderboardId)
        .listen((_) => load());
  }

  final ArenaRepository _repository;
  final ArenaSeenRepository _seen;
  final String leaderboardId;
  late final StreamSubscription<String> _changes;

  /// Ответ старого запроса не затирает новый.
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    ArenaDayState next;
    try {
      next = ArenaDayLoaded(await _repository.leaderboard(leaderboardId));
    } on ArenaFailure {
      next = const ArenaDayUnavailable();
    }
    if (isClosed || request != _request) return;
    emit(next);
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
