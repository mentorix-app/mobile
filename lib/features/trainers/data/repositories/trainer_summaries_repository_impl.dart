import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';

/// Сводки S-09 и «Сегодня» целиком из `GET /client/trainers`
/// (`program_summary`): программа каждого тренера отдельно не грузится.
/// Тренер, которого нет в ответе, получает сводку со статусом `unknown`.
class TrainerSummariesRepositoryImpl implements TrainerSummariesRepository {
  TrainerSummariesRepositoryImpl(this._source);

  final TrainerSummariesDataSource _source;

  @override
  Future<Map<String, TrainerSummary>> summaries(List<String> trainerIds) async {
    final fromApi = {
      for (final summary in await _source.summaries(trainerIds))
        summary.trainerId: summary,
    };

    return {
      for (final id in trainerIds)
        id: fromApi[id] ?? TrainerSummary(trainerId: id),
    };
  }
}
