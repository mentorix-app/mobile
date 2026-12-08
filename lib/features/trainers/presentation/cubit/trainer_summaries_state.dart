import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';

/// Сводки программ для карточек S-09. Ошибку экран не показывает: список
/// тренеров и его ошибки — в `TrainersCubit`, а карточка без сводки остаётся
/// рабочей (имя и переход в программу).
class TrainerSummariesState extends Equatable {
  const TrainerSummariesState({this.summaries = const {}, this.loading = false});

  /// По `trainer_id`.
  final Map<String, TrainerSummary> summaries;

  /// Идёт первая загрузка: у карточек скелетон вместо прогресса.
  final bool loading;

  TrainerSummary? of(String trainerId) => summaries[trainerId];

  @override
  List<Object?> get props => [summaries, loading];
}
