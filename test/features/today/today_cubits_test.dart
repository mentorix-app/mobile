import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/calendar/data/datasources/fake_completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/data/datasources/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/today/data/datasources/workout_next_workout_source.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';

import '../../helpers/workout_builders.dart';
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

  group('WorkoutNextWorkoutSource', () {
    test('следующий день, без программы, упавшая программа пропущена', () async {
      final repo = FakeWorkoutRepository()
        ..trainersResult = const [
          LinkedTrainer(trainerId: 'aziz', trainerDisplayName: 'Aziz'),
        ]
        ..programResult = stageProgram();
      final items = await WorkoutNextWorkoutSource(repository: repo).load();
      expect(items.single.kind, NextWorkoutKind.next);
      expect(items.single.weekNumber, 1);
      expect(items.single.dayNumber, 1);
      expect(items.single.totalDays, 3);

      repo.programFailure = const WorkoutNotLinkedFailure();
      expect(await WorkoutNextWorkoutSource(repository: repo).load(), isEmpty);
    });

    test('ошибка списка тренеров — TodayFailure', () async {
      final repo = FakeWorkoutRepository()
        ..trainersFailure = const WorkoutNetworkFailure();
      await expectLater(
        WorkoutNextWorkoutSource(repository: repo).load(),
        throwsA(isA<TodayNetworkFailure>()),
      );
    });

    test('кубит сообщает напоминаниям, есть ли программа', () async {
      final repo = FakeWorkoutRepository()
        ..trainersResult = const [
          LinkedTrainer(trainerId: 'aziz', trainerDisplayName: 'Aziz'),
        ];
      bool? reported;
      final cubit = NextWorkoutCubit(
        source: WorkoutNextWorkoutSource(repository: repo),
        onProgramsResolved: ({required hasProgram}) async => reported = hasProgram,
      );
      await cubit.load();
      expect(cubit.state.data?.single.kind, NextWorkoutKind.noProgram);
      expect(reported, isFalse);
      await cubit.close();
    });
  });
}
