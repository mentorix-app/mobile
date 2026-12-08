import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';

/// Сводки без бэкенда (флаг `useFakeData`): для показа S-09 до BE-0.4. Значения
/// детерминированы по порядку тренеров, как в концепте: первый — с прогрессом
/// и Ареной, второй — без Арены, третий — без программы.
class TrainerSummariesFakeDataSource implements TrainerSummariesDataSource {
  TrainerSummariesFakeDataSource({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  @override
  Future<List<TrainerSummary>> summaries(List<String> trainerIds) async {
    final now = _now();

    return [
      for (final (index, id) in trainerIds.indexed)
        switch (index % 3) {
          0 => TrainerSummary(
            trainerId: id,
            status: ProgramSummaryStatus.available,
            program: ProgramSummary(
              programId: 'fake-program-$index',
              name: 'Strength 8 weeks',
              nameRu: 'Сила 8 недель',
              totalTrainingDays: 32,
              completedDays: 6,
              nextDay: const NextProgramDay(
                weekNumber: 2,
                dayNumber: 3,
                dayKey: 'fake-w2d3',
              ),
              lastCompletedAt: now.subtract(const Duration(days: 1)),
              hasLeaderboardNext: true,
            ),
          ),
          1 => TrainerSummary(
            trainerId: id,
            status: ProgramSummaryStatus.available,
            program: ProgramSummary(
              programId: 'fake-program-$index',
              name: 'Mobility',
              nameRu: 'Мобильность',
              totalTrainingDays: 12,
              completedDays: 3,
              nextDay: const NextProgramDay(
                weekNumber: 2,
                dayNumber: 1,
                dayKey: 'fake-w2d1',
              ),
              lastCompletedAt: now.subtract(const Duration(days: 7)),
            ),
          ),
          _ => TrainerSummary(
            trainerId: id,
            status: ProgramSummaryStatus.noProgram,
          ),
        },
    ];
  }
}
