import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/widgets/app_expand_chevron.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_leaderboard.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_body.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/collapsible_day_block.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_map_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_note_sticker.dart';

import '../../helpers/workout_app_harness.dart';
import '../../helpers/workout_builders.dart';
import '../../helpers/workout_fakes.dart';

/// S-10 и S-11 v1.0: светлая тема, русский, узкий экран и крупный шрифт — без
/// переполнений; блоки выполненного дня свёрнуты.
void main() {
  late FakeWorkoutRepository repository;
  late WorkoutAppHarness app;

  final fran = ProgramBlock(
    id: 'fran',
    type: BlockType.forTime,
    rounds: 3,
    timeCapSec: 720,
    instruction: '21-15-9',
    exercises: [exercise('Thruster', reps: '21-15-9', instruction: '43 кг')],
    leaderboard: const BlockLeaderboard(leaderboardId: 'lb', title: 'Fran', scoreType: 'time'),
  );

  TrainerProgram program({Set<String> completed = const {}}) => TrainerProgram(
    trainerId: 'aziz',
    trainerName: 'Алексей Смирнов',
    assignment: trainerProgram(const []).assignment,
    program: Program(
      id: 'p',
      name: 'Сила',
      nameRu: 'Сила 8 недель',
      weeks: [
        for (var w = 1; w <= 8; w++)
          week(w, [
            trainingDay(1, key: 'a$w', blocks: [
              noteBlock('Сегодня без отказа: оставь 1–2 повтора в запасе. ' * 4),
              block(BlockType.superset, rounds: 4, exercises: [exercise('Тяга штанги в наклоне', reps: '10'), exercise('Подъём на бицепс', reps: '12')]),
              fran,
            ]),
            noteDay(2, key: 'n$w', text: 'Отдых. Прогулка 40 минут.'),
            trainingDay(3, key: 'c$w'),
            restDay(4, key: 'r$w'),
            trainingDay(5, key: 'e$w'),
            trainingDay(6, key: 'f$w'),
            restDay(7, key: 'g$w'),
          ]),
      ],
    ),
    completedDayKeys: completed,
    completedAt: {for (final k in completed) k: DateTime.utc(2026, 11, 23, 10)},
  );

  setUp(() {
    repository = FakeWorkoutRepository()..programResult = program(completed: {'a1', 'c1', 'e1'});
    app = WorkoutAppHarness(repository);
  });

  tearDown(() => app.dispose());

  for (final (size, scale) in [(const Size(320, 640), 1.3), (const Size(402, 874), 2.0)]) {
    testWidgets('S-10 карта, светлая, ru, ${size.width.toInt()} px, шрифт ×$scale', (tester) async {
      await app.pump(
        tester,
        locale: const Locale('ru'),
        theme: AppTheme.light,
        size: size,
        textScale: scale,
      );

      expect(find.byType(ProgramMapCard), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('ещё 3 недели'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('S-11 день, светлая, ru, ${size.width.toInt()} px, шрифт ×$scale', (tester) async {
      repository.programResult = program();
      await app.pump(
        tester,
        initialPath: RouteNames.workoutDayPath('aziz', 'a2'),
        locale: const Locale('ru'),
        theme: AppTheme.light,
        size: size,
        textScale: scale,
      );

      expect(find.byType(TrainerNoteSticker), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('S-11 день отдыха, светлая, ru, ${size.width.toInt()} px', (tester) async {
      await app.pump(
        tester,
        initialPath: RouteNames.workoutDayPath('aziz', 'n1'),
        locale: const Locale('ru'),
        theme: AppTheme.light,
        size: size,
        textScale: scale,
      );

      expect(find.text('Следующая тренировка'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('выполненный день: обычные блоки свёрнуты, тап разворачивает', (tester) async {
    await app.pump(
      tester,
      initialPath: RouteNames.workoutDayPath('aziz', 'a1'),
      locale: const Locale('ru'),
    );

    expect(find.byType(CollapsibleDayBlock), findsOneWidget, reason: 'суперсет; Арена и заметка не сворачиваются');
    expect(find.byType(BlockBody), findsNothing);
    expect(find.textContaining('Тяга штанги в наклоне, Подъём на бицепс'), findsOneWidget);

    final chevron = find.descendant(
      of: find.byType(CollapsibleDayBlock),
      matching: find.byType(AppExpandChevron),
    );
    final chevronAt = tester.getTopLeft(chevron);
    await tester.tap(chevron);
    await tester.pumpAndSettle();

    expect(find.byType(BlockBody), findsOneWidget);
    expect(find.text('Свернуть'), findsNothing);
    expect(tester.getTopLeft(chevron), chevronAt, reason: 'шеврон не уезжает');
    await tester.tap(chevron);
    await tester.pumpAndSettle();
    expect(find.byType(BlockBody), findsNothing);
  });
}
