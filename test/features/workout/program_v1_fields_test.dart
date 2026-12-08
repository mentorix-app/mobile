import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/workout/data/models/trainer_program_model.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';

/// Новые поля v1.0: F0 (видео, превью, описание, Арена блока), F11 (заметка
/// тренера) и BE-10.2 (`completed_at`). Все аддитивные: их отсутствие, `null` и
/// мусор разбор не роняют.
TrainerProgram parse(Map<String, dynamic> json) =>
    TrainerProgramModel.fromJson(json, trainerId: 't');

Map<String, dynamic> withBlocks(
  List<Map<String, dynamic>> blocks, {
  List<Object> completed = const [],
}) => {
  'assignment': {
    'assignment_id': 'a',
    'program_version_id': 'v',
    'completion_cycle_id': 'c',
  },
  'program': {
    'program_id': 'p',
    'name': 'P',
    'weeks': [
      {
        'id': 'w',
        'week_number': 1,
        'days': [
          {'id': 'd', 'day_key': 'k', 'day_number': 1, 'blocks': blocks},
        ],
      },
    ],
  },
  'completed_days': completed,
};

ProgramDay dayOf(Map<String, dynamic> json) =>
    parse(json).weeks.single.days.single;

ProgramBlock blockOf(Map<String, dynamic> block) =>
    dayOf(withBlocks([block])).blocks.single;

ProgramExercise exerciseOf(Map<String, dynamic> exercise) => blockOf({
  'id': 'b',
  'block_type': 'single',
  'exercises': [exercise],
}).exercises.single;

void main() {
  group('упражнение: видео, превью, описание (BE-0.1)', () {
    test('все поля на месте', () {
      final e = exerciseOf({
        'id': 'e',
        'exercise_name': 'Thruster',
        'video_url': 'https://www.youtube.com/watch?v=abc',
        'preview_image_url': 'https://cdn.example.com/t.jpg',
        'description': 'Front squat into press',
        'description_ru': ' Присед и жим ',
        'unknown_field': {'x': 1},
      });

      expect(e.videoUrl, Uri.parse('https://www.youtube.com/watch?v=abc'));
      expect(e.previewImageUrl, Uri.parse('https://cdn.example.com/t.jpg'));
      expect(e.description, 'Front squat into press');
      expect(e.descriptionRu, 'Присед и жим');
    });

    test('полей нет — null и пусто (старый сервер)', () {
      final e = exerciseOf({'id': 'e', 'exercise_name': 'A'});

      expect(e.videoUrl, isNull);
      expect(e.previewImageUrl, isNull);
      expect(e.description, '');
      expect(e.descriptionRu, '');
    });

    test('null, пустые строки, числа и чужие схемы — null', () {
      final e = exerciseOf({
        'id': 'e',
        'exercise_name': 'A',
        'video_url': 'javascript:alert(1)',
        'preview_image_url': 42,
        'description': null,
        'description_ru': 7,
      });
      expect(e.videoUrl, isNull);
      expect(e.previewImageUrl, isNull);
      expect(e.description, '');
      expect(e.descriptionRu, '');

      for (final bad in ['', '   ', 'not a url', 'file:///etc/passwd', '/relative']) {
        expect(exerciseOf({'id': 'e', 'video_url': bad}).videoUrl, isNull, reason: bad);
      }
    });
  });

  group('Арена блока (BE-0.2)', () {
    test('объект разбирается', () {
      final b = blockOf({
        'id': 'b',
        'block_type': 'for_time',
        'exercises': [{'id': 'e', 'exercise_name': 'A'}],
        'leaderboard': {
          'leaderboard_id': 'lb-1',
          'title': 'Fran',
          'score_type': 'time',
          'results_count': 3,
        },
      });

      expect(b.leaderboard?.leaderboardId, 'lb-1');
      expect(b.leaderboard?.title, 'Fran');
      expect(b.leaderboard?.scoreType, 'time');
      expect(b.hasLeaderboard, isTrue);
    });

    test('null, нет ключа, не объект, без leaderboard_id — Арены нет', () {
      for (final raw in <Object?>[null, 'x', 1, <String, dynamic>{}, {'title': 'Fran'}]) {
        final b = blockOf({
          'id': 'b',
          'block_type': 'amrap',
          'exercises': [{'id': 'e', 'exercise_name': 'A'}],
          'leaderboard': raw,
        });
        expect(b.leaderboard, isNull, reason: '$raw');
      }
      expect(blockOf({'id': 'b', 'block_type': 'amrap'}).leaderboard, isNull);
    });

    test('пустые title и score_type допустимы', () {
      final b = blockOf({
        'id': 'b',
        'block_type': 'amrap',
        'leaderboard': {'leaderboard_id': 'lb', 'title': null},
      });
      expect(b.leaderboard?.title, '');
      expect(b.leaderboard?.scoreType, '');
    });
  });

  group('заметка тренера (F11)', () {
    test('note: текст в instruction, упражнения и Арена не читаются', () {
      final b = blockOf({
        'id': 'n',
        'block_type': 'note',
        'instruction': 'Отдых.\nПрогулка 40 минут',
        'exercises': [{'id': 'e', 'exercise_name': 'A'}],
        'leaderboard': {'leaderboard_id': 'lb'},
      });

      expect(b.type, BlockType.note);
      expect(b.isNote, isTrue);
      expect(b.instruction, 'Отдых.\nПрогулка 40 минут');
      expect(b.exercises, isEmpty);
      expect(b.leaderboard, isNull);
      expect(b.hasExercises, isFalse);
    });

    test('день только с заметками — отдых: не отмечается, не считается', () {
      final json = withBlocks([
        {'id': 'n', 'block_type': 'note', 'instruction': 'Отдых'},
      ]);
      final program = parse(json);
      final day = program.weeks.single.days.single;

      expect(day.isRest, isTrue);
      expect(day.canComplete, isFalse);
      expect(day.hasTrainerNote, isTrue);
      expect(program.totalTrainingDays, 0);
      expect(program.completionTargetFor('k'), isNull);
    });

    test('заметка рядом с упражнением — день тренировочный, заметка не в типах', () {
      final day = dayOf(withBlocks([
        {'id': 'n', 'block_type': 'note', 'instruction': 'Без отказа'},
        {'id': 'b', 'block_type': 'amrap', 'exercises': [{'id': 'e', 'exercise_name': 'A'}]},
      ]));

      expect(day.isTraining, isTrue);
      expect(day.canComplete, isTrue);
      expect(day.groupTypes, [BlockType.amrap]);
      expect(day.exerciseCount, 1);
      expect(day.trainingBlockCount, 1);
      expect(day.notes.single.instruction, 'Без отказа');
    });
  });

  group('completed_at у completed_days (BE-10.2)', () {
    test('дата разбирается в UTC, без даты день всё равно выполнен', () {
      final program = parse(withBlocks(
        [
          {'id': 'b', 'block_type': 'single', 'exercises': [{'id': 'e', 'exercise_name': 'A'}]},
        ],
        completed: [
          {'day_key': 'k', 'completed_at': '2026-11-25T14:40:00Z', 'completion_id': 'c1'},
        ],
      ));
      final day = program.weeks.single.days.single;

      expect(program.isCompleted(day), isTrue);
      expect(program.completedAtFor(day), DateTime.utc(2026, 11, 25, 14, 40));
    });

    test('нет поля, null или мусор — даты нет, выполненность остаётся', () {
      for (final at in <Object?>[null, 'вчера', 123]) {
        final program = parse(withBlocks(
          [
            {'id': 'b', 'block_type': 'single', 'exercises': [{'id': 'e', 'exercise_name': 'A'}]},
          ],
          completed: [
            {'day_key': 'k', 'completed_at': at},
          ],
        ));
        final day = program.weeks.single.days.single;
        expect(program.isCompleted(day), isTrue, reason: '$at');
        expect(program.completedAtFor(day), isNull, reason: '$at');
      }
    });
  });
}
