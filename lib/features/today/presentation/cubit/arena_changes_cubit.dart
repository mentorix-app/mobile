import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/domain/repositories/arena_changes_source.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';

/// «Арена · с прошлого раза». Пусто или ошибка — блок скрыт (F7: «блок скрыт»).
class ArenaChangesCubit extends Cubit<TodayBlockState<List<ArenaChange>>> {
  ArenaChangesCubit({required ArenaChangesSource source})
    : _source = source,
      super(const TodayBlockState());

  final ArenaChangesSource _source;

  Future<void> load() async {
    emit(state.loading());
    try {
      final items = await _source.load();
      if (isClosed) return;
      emit(state.loaded(items));
    } on TodayFailure catch (failure) {
      if (isClosed) return;
      emit(state.failed(failure));
    }
  }
}
