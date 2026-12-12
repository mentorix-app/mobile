import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';

/// Одна отметка по `completion_id` (`GET /client/completions/{id}`): результат
/// и ответ тренера в карточке «Выполнено» экрана дня.
class CompletionDetailsCubit extends Cubit<TodayBlockState<DayCompletion>> {
  CompletionDetailsCubit({
    required CompletionsRepository completions,
    required this.completionId,
  }) : _completions = completions,
       super(const TodayBlockState());

  final CompletionsRepository _completions;
  final String completionId;

  Future<void> load() async {
    emit(state.loading());
    try {
      final completion = await _completions.byId(completionId);
      if (isClosed) return;
      emit(state.loaded(completion));
    } on CompletionsFailure catch (failure) {
      if (isClosed) return;
      emit(state.failed(failure));
    }
  }
}
