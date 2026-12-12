import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import '../../helpers/fake_completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import '../../helpers/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/today/data/datasources/summaries_next_workout_source.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';

import '../../helpers/trainer_summaries_fakes.dart';
import '../../helpers/workout_fakes.dart';

void main() {
  final now = DateTime(2026, 11, 26, 12);

  CompletionsRepositoryImpl completions() => CompletionsRepositoryImpl(
    dataSource: FakeCompletionsDataSource(now: () => now, latency: Duration.zero),
  );

  group('WeekStripCubit', () {
    test('неделя: отметки, стикер на сегодня, листание назад', () async {
      final cubit = WeekStripCubit(
        completions: completions(),
        stickers: StickersRepositoryImpl(
          dataSource: FakeStickersDataSource(now: () => now, latency: Duration.zero),
        ),
        now: () => now,
      );
      await cubit.load();
      expect(cubit.state.weekStart, DateTime(2026, 11, 23));
      expect(cubit.state.weekCompletions, 2);
      expect(cubit.state.todaySticker?.text, contains('Футбол'));

      await cubit.showWeek(1);
      expect(cubit.state.weekStart, DateTime(2026, 11, 16));
      expect(cubit.state.isCurrentWeek, isFalse);
      // Стикер на сегодня не пропадает при листании.
      expect(cubit.state.todaySticker, isNotNull);
      await cubit.close();
    });

    test('ошибка стикеров не ломает отметки (MOB-7.2)', () async {
      final stickerSource = FakeStickersDataSource(now: () => now, latency: Duration.zero)
        ..nextFailure = const StickerNetworkFailure();
      final cubit = WeekStripCubit(
        completions: completions(),
        stickers: StickersRepositoryImpl(dataSource: stickerSource),
        now: () => now,
      );
      await cubit.load();
      expect(cubit.state.status, LoadStatus.loaded);
      expect(cubit.state.stickersStatus, LoadStatus.failure);
      await cubit.close();
    });
  });

  test('последний ответ тренера — самый свежий с ответом', () async {
    final cubit = LastReplyCubit(completions: completions(), now: () => now);
    await cubit.load();
    expect(cubit.state.data?.completionId, 'fake-completion-2');
    await cubit.close();
  });

  group('SummariesNextWorkoutSource', () {
    const trainers = [
      LinkedTrainer(trainerId: 'aziz', trainerDisplayName: 'Aziz'),
      LinkedTrainer(trainerId: 'ivan', trainerDisplayName: 'Ivan'),
      LinkedTrainer(trainerId: 'olga', trainerDisplayName: 'Olga'),
    ];

    test('следующий день, без программы, пройдено, без сводки пропущен', () async {
      final repo = FakeWorkoutRepository()..trainersResult = trainers;
      final summaries = FakeTrainerSummariesRepository()
        ..result = const {
          'aziz': TrainerSummary(
            trainerId: 'aziz',
            status: ProgramSummaryStatus.available,
            program: ProgramSummary(
              programId: 'p',
              name: 'Strength',
              nameRu: 'Сила',
              totalTrainingDays: 3,
              completedDays: 1,
              nextDay: NextProgramDay(weekNumber: 1, dayNumber: 2, dayKey: 'k'),
            ),
          ),
          'ivan': TrainerSummary(
            trainerId: 'ivan',
            status: ProgramSummaryStatus.noProgram,
          ),
          'olga': TrainerSummary(
            trainerId: 'olga',
            status: ProgramSummaryStatus.available,
            program: ProgramSummary(
              programId: 'p',
              name: 'A',
              nameRu: '',
              totalTrainingDays: 2,
              completedDays: 2,
            ),
          ),
        };
      final source = SummariesNextWorkoutSource(
        repository: repo,
        summaries: summaries,
      );

      final items = await source.load();
      expect(items.map((e) => e.kind), [
        NextWorkoutKind.next,
        NextWorkoutKind.noProgram,
        NextWorkoutKind.finished,
      ]);
      expect(items.first.dayNumber, 2);
      expect(items.first.completedDays, 1);
      expect(items.first.totalDays, 3);
      // Программы тренеров не грузились.
      expect(repo.programCalls, 0);

      summaries.result = const {};
      expect(await source.load(), isEmpty);
    });

    test('ошибка списка тренеров — TodayFailure', () async {
      final repo = FakeWorkoutRepository()
        ..trainersFailure = const WorkoutNetworkFailure();
      await expectLater(
        SummariesNextWorkoutSource(
          repository: repo,
          summaries: FakeTrainerSummariesRepository(),
        ).load(),
        throwsA(isA<TodayNetworkFailure>()),
      );
    });

    test('кубит сообщает напоминаниям, есть ли программа', () async {
      final repo = FakeWorkoutRepository()..trainersResult = trainers.sublist(1, 2);
      final summaries = FakeTrainerSummariesRepository()
        ..result = const {
          'ivan': TrainerSummary(
            trainerId: 'ivan',
            status: ProgramSummaryStatus.noProgram,
          ),
        };
      bool? reported;
      final cubit = NextWorkoutCubit(
        source: SummariesNextWorkoutSource(repository: repo, summaries: summaries),
        onProgramsResolved: ({required hasProgram}) async => reported = hasProgram,
      );
      await cubit.load();
      expect(cubit.state.data?.single.kind, NextWorkoutKind.noProgram);
      expect(reported, isFalse);
      await cubit.close();
    });
  });
}
