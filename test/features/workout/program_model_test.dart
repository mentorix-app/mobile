import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/workout/data/models/trainer_program_model.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';

import '../../helpers/talker_capture.dart';
import '../../helpers/workout_builders.dart';

const _trainerId = 'trainer-1';

TrainerProgram parse(Map<String, dynamic> json) =>
    TrainerProgramModel.fromJson(json, trainerId: _trainerId);

/// Программа с одной неделей и одним днём, чтобы проверять разбор по частям.
Map<String, dynamic> withDay(Map<String, dynamic> day) => {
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
        'days': [day],
      },
    ],
  },
  'completed_days': <Object>[],
};

void main() {
  group('живой образец docs/samples/client_program.json (v2, 2026-11-08)', () {
    late TrainerProgram program;

    setUp(() => program = parse(loadProgramSample()));

    ProgramDay day(int number) =>
        program.weeks.first.days.firstWhere((d) => d.dayNumber == number);

    test('тренер, назначение, программа', () {
      expect(program.trainerId, _trainerId);
      expect(program.trainerName, 'Test Trainer');
      expect(program.hasProgram, isTrue);
      expect(program.assignment!.assignmentId, '00000000-0000-4000-8000-000000000002');
      expect(program.assignment!.programVersionId, '00000000-0000-4000-8000-000000000004');
      expect(program.assignment!.completionCycleId, '00000000-0000-4000-8000-000000000005');
      expect(program.assignment!.canMarkDays, isTrue);
      expect(program.assignment!.assignedAt, DateTime.utc(2026, 11, 8, 17, 22, 4, 586, 235));
      expect(program.program!.name, 'Mentorix-app');
      expect(program.program!.nameRu, 'Mentorix-app (тест)');
      expect(program.completedDayKeys, isEmpty);
    });

    test('одна неделя, семь дней', () {
      expect(program.weeks.map((w) => w.weekNumber), [1]);
      expect(program.weeks.single.days.length, 7);
    });

    test('дни 3, 6 и 7 — отдых: blocks пуст', () {
      final rest = [
        for (final d in program.weeks.single.days)
          if (d.isRest) d.dayNumber,
      ];

      expect(rest, [3, 6, 7]);
      expect(day(3).canComplete, isFalse);
    });

    test('день 1: single (Back Squat 5×5), суперсет на 4 раунда, single (Arnold Press, sets 3)', () {
      final d = day(1);

      expect(d.dayKey, '00000000-0000-4000-8000-000000000008');
      expect(d.blocks.map((b) => b.type), [BlockType.single, BlockType.superset, BlockType.single]);
      expect(d.groupTypes, [BlockType.superset]);
      expect(d.canComplete, isTrue);

      final squat = d.blocks[0].exercises.single;
      expect(squat.name, 'Back Squat');
      expect(squat.nameRu, 'Приседания со штангой на спине');
      expect(squat.sets, '5');
      expect(squat.reps, '5');
      expect(squat.instruction, 'Rest 2-3 min between sets. Keep the back neutral.');

      final superset = d.blocks[1];
      expect(superset.rounds, 4);
      expect(superset.durationSec, isNull);
      expect(superset.instruction, 'Alternate the two exercises, rest 90 sec after each pair.');
      expect(superset.exercises.map((e) => e.name), ['Barbell Bench Press', 'Barbell Row']);
      expect(superset.exercises.map((e) => e.sets), [null, null], reason: 'у групп ключа sets нет');
      expect(superset.exercises.map((e) => e.reps), ['8-10', '10']);

      final press = d.blocks[2].exercises.single;
      expect(press.name, 'Arnold Press');
      expect(press.sets, '3');
      expect(press.reps, isNull);
    });

    test('single: все пять параметров блока приходят null (ключи есть)', () {
      for (final b in day(1).blocks.where((b) => b.type == BlockType.single)) {
        expect(b.hasParams, isFalse);
        expect(b.rounds, isNull);
        expect(b.restSec, isNull);
      }
    });

    test('день 2: EMOM на 10 раундов', () {
      final block = day(2).blocks.single;

      expect(block.type, BlockType.emom);
      expect(block.rounds, 10);
      expect(block.exercises.map((e) => e.sets), [null, null]);
      expect(block.exercises.map((e) => e.reps), ['15', '10']);
    });

    test('день 4: AMRAP на 12 минут', () {
      final block = day(4).blocks.single;

      expect(block.type, BlockType.amrap);
      expect(block.durationSec, 720);
      expect(block.rounds, isNull);
      expect(block.exercises.map((e) => e.sets), [null, null]);
      expect(block.exercises.map((e) => e.reps), ['12', '8']);
    });

    test('день 5: на время (3 раунда, лимит 15 мин) и интервалы (8 × 0:40 / 0:20)', () {
      final blocks = day(5).blocks;

      expect(blocks.map((b) => b.type), [BlockType.forTime, BlockType.intervals]);
      expect(blocks[0].rounds, 3);
      expect(blocks[0].timeCapSec, 900);
      expect(blocks[0].durationSec, isNull);
      expect(blocks[1].rounds, 8);
      expect(blocks[1].workSec, 40);
      expect(blocks[1].restSec, 20);
      expect(blocks[1].timeCapSec, isNull);
    });

    test('прогресс: четыре тренировочных дня, ничего не отмечено', () {
      expect(program.totalTrainingDays, 4);
      expect(program.completedTrainingDays, 0);
      expect(program.isFinished, isFalse);
    });

    test('completed_days с сервера: чужой ключ в подсчёте не участвует', () {
      final json = loadProgramSample();
      json['completed_days'] = [
        {'day_key': '00000000-0000-4000-8000-000000000008'},
        {'day_key': 'ключ-удалённого-дня'},
      ];

      final parsed = parse(json);

      expect(parsed.completedDayKeys, hasLength(2));
      expect(parsed.completedTrainingDays, 1);
      expect(parsed.isCompleted(parsed.weeks.first.days.first), isTrue);
      expect(parsed.isCompleted(parsed.weeks.first.days[1]), isFalse);
    });

    test('день отдыха с ключом в completed_days не считается выполненным днём', () {
      final json = loadProgramSample();
      json['completed_days'] = [
        {'day_key': '00000000-0000-4000-8000-000000000028'}, // день 3, отдых
      ];

      expect(parse(json).completedTrainingDays, 0);
    });
  });

  group('нет программы', () {
    test('assignment и program null — не ошибка', () {
      final program = parse({'assignment': null, 'program': null, 'completed_days': <Object>[]});

      expect(program.hasProgram, isFalse);
      expect(program.weeks, isEmpty);
      expect(program.completedDayKeys, isEmpty);
      expect(program.totalTrainingDays, 0);
      expect(program.isFinished, isFalse);
    });

    test('назначение без программы (и наоборот) — программы нет', () {
      expect(
        parse({'assignment': {'assignment_id': 'a'}, 'program': null}).hasProgram,
        isFalse,
      );
      expect(
        parse({'assignment': null, 'program': {'program_id': 'p', 'name': 'P'}}).hasProgram,
        isFalse,
      );
    });

    test('пустой объект: ни одного ключа — без исключения', () {
      final program = parse(<String, dynamic>{});

      expect(program.hasProgram, isFalse);
      expect(program.trainerName, '');
      expect(program.completedDayKeys, isEmpty);
    });
  });

  group('терпимость к полям', () {
    test('sets/reps: null, пусто, пробелы, число, отсутствие', () {
      final program = parse(
        withDay({
          'id': 'd',
          'day_key': 'k',
          'day_number': 1,
          'blocks': [
            {
              'id': 'b',
              'block_type': 'single',
              'exercises': [
                {'id': '1', 'exercise_name': 'A', 'sets': null, 'reps': ''},
                {'id': '2', 'exercise_name': 'B', 'sets': '  ', 'reps': 12},
                {'id': '3', 'exercise_name': 'C', 'sets': 3},
                {'id': '4', 'exercise_name': 'D'},
              ],
            },
          ],
        }),
      );

      final exercises = program.weeks.single.days.single.blocks.single.exercises;
      expect(exercises.map((e) => e.sets), [null, null, '3', null]);
      expect(exercises.map((e) => e.reps), [null, '12', null, null]);
    });

    test('name_ru и instruction: нет, null, пусто', () {
      final program = parse(
        withDay({
          'id': 'd',
          'day_key': 'k',
          'day_number': 1,
          'blocks': [
            {
              'id': 'b',
              'block_type': 'single',
              'instruction': null,
              'exercises': [
                {'id': '1', 'exercise_name': 'A', 'exercise_name_ru': null, 'instruction': null},
                {'id': '2', 'exercise_name': 'B'},
              ],
            },
          ],
        }),
      );

      final block = program.weeks.single.days.single.blocks.single;
      expect(block.instruction, '');
      expect(block.exercises.map((e) => e.nameRu), ['', '']);
      expect(block.exercises.map((e) => e.instruction), ['', '']);
    });

    test('неизвестный block_type — unknown, ключ пишется в debug-лог', () {
      final program = parse(
        withDay({
          'id': 'd',
          'day_key': 'k',
          'day_number': 1,
          'blocks': [
            {'id': 'b1', 'block_type': 'tabata_2030', 'exercises': [{'id': 'e', 'exercise_name': 'A'}]},
            {'id': 'b2', 'exercises': [{'id': 'e', 'exercise_name': 'B'}]},
            {'id': 'b3', 'block_type': null, 'exercises': [{'id': 'e', 'exercise_name': 'C'}]},
          ],
        }),
      );

      final day = program.weeks.single.days.single;
      expect(day.blocks.map((b) => b.type), [BlockType.unknown, BlockType.unknown, BlockType.unknown]);
      expect(day.groupTypes, [BlockType.unknown]);
      expect(loggedMessages().join('\n'), contains('unknown type "tabata_2030"'));
    });

    test('все 13 ключей API распознаются (12 типов бэкенда и note)', () {
      const keys = [
        'single', 'emom', 'amrap', 'for_time', 'intervals', 'chipper',
        'superset', 'skill_work', 'strength', 'conditioning', 'gymnastics',
        'weightlifting', 'note',
      ];

      final types = [for (final key in keys) BlockType.fromKey(key)];

      expect(types, isNot(contains(BlockType.unknown)));
      expect(types.toSet(), hasLength(13));
      expect([for (final t in types) t.key], keys);
      expect(BlockType.fromKey(null), BlockType.unknown);
      expect(BlockType.fromKey(''), BlockType.unknown);
      expect(BlockType.fromKey('SINGLE'), BlockType.unknown);
    });

    test('ladder, death_by и complex убраны (MOB-0.3) — запасной блок', () {
      for (final key in ['ladder', 'death_by', 'complex']) {
        expect(BlockType.fromKey(key), BlockType.unknown, reason: key);
      }
    });

    test('день без day_key: виден, но отметить нельзя', () {
      final day = parse(
        withDay({'id': 'd', 'day_number': 2, 'blocks': [
          {'id': 'b', 'block_type': 'single', 'exercises': [{'id': 'e', 'exercise_name': 'A'}]},
        ]}),
      ).weeks.single.days.single;

      expect(day.dayKey, '');
      expect(day.isTraining, isTrue);
      expect(day.canComplete, isFalse);
    });

    test('блок без упражнений остаётся, но день без упражнений — отдых (R-11.4)', () {
      final day = parse(
        withDay({'id': 'd', 'day_key': 'k', 'day_number': 1, 'blocks': [
          {'id': 'b', 'block_type': 'emom', 'exercises': <Object>[]},
        ]}),
      ).weeks.single.days.single;

      expect(day.blocks, hasLength(1));
      expect(day.isRest, isTrue);
      expect(day.exerciseCount, 0);
      expect(day.canComplete, isFalse);
    });

    test('назначение без идентификаторов: программу видно, отметить нельзя', () {
      final json = withDay({'id': 'd', 'day_key': 'k', 'day_number': 1});
      json['assignment'] = {'assignment_id': 'a', 'completion_cycle_id': null};

      final parsed = parse(json);

      expect(parsed.hasProgram, isTrue);
      expect(parsed.assignment!.canMarkDays, isFalse);
      expect(parsed.assignment!.programVersionId, '');
    });

    test('неделя из трёх дней, имя тренера пустое, name_ru нет', () {
      final json = {
        'trainer_display_name': '   ',
        'assignment': {'assignment_id': 'a', 'program_version_id': 'v', 'completion_cycle_id': 'c'},
        'program': {
          'program_id': 'p',
          'name': 'Только английское',
          'weeks': [
            {
              'id': 'w',
              'week_number': 3,
              'days': [
                {'id': '1', 'day_key': 'k1', 'day_number': 1, 'blocks': <Object>[]},
                {'id': '2', 'day_key': 'k2', 'day_number': 2, 'blocks': <Object>[]},
                {'id': '3', 'day_key': 'k3', 'day_number': 3, 'blocks': <Object>[]},
              ],
            },
          ],
        },
        'completed_days': <Object>[],
      };

      final parsed = parse(json);

      expect(parsed.trainerName, '');
      expect(parsed.program!.nameRu, '');
      expect(parsed.weeks.single.weekNumber, 3);
      expect(parsed.weeks.single.days, hasLength(3));
    });

    test('неизвестные поля игнорируются', () {
      final json = loadProgramSample()
        ..['future_field'] = {'a': 1}
        ..['program'] = {
          ...(loadProgramSample()['program'] as Map<String, dynamic>),
          'category': 'new_category',
          'difficulty': null,
          'brand_new': true,
        };

      expect(parse(json).hasProgram, isTrue);
    });
  });

  group('порядок', () {
    test('недели, дни, блоки и упражнения — по sort_order', () {
      final json = {
        'assignment': {'assignment_id': 'a', 'program_version_id': 'v', 'completion_cycle_id': 'c'},
        'program': {
          'program_id': 'p',
          'name': 'P',
          'weeks': [
            {
              'id': 'w2', 'week_number': 2, 'sort_order': 2,
              'days': <Object>[],
            },
            {
              'id': 'w1', 'week_number': 1, 'sort_order': 1,
              'days': [
                {'id': 'd2', 'day_number': 2, 'sort_order': 2, 'blocks': <Object>[]},
                {
                  'id': 'd1', 'day_number': 1, 'sort_order': 1,
                  'blocks': [
                    {
                      'id': 'b2', 'block_type': 'single', 'sort_order': 2,
                      'exercises': [
                        {'id': 'e2', 'exercise_name': 'Второе', 'sort_order': 2},
                        {'id': 'e1', 'exercise_name': 'Первое', 'sort_order': 1},
                      ],
                    },
                    {'id': 'b1', 'block_type': 'superset', 'sort_order': 1, 'exercises': <Object>[]},
                  ],
                },
              ],
            },
          ],
        },
      };

      final parsed = parse(json);

      expect(parsed.weeks.map((w) => w.weekNumber), [1, 2]);
      final days = parsed.weeks.first.days;
      expect(days.map((d) => d.dayNumber), [1, 2]);
      expect(days.first.blocks.map((b) => b.id), ['b1', 'b2']);
      expect(days.first.blocks.last.exercises.map((e) => e.name), ['Первое', 'Второе']);
    });

    test('равный или отсутствующий sort_order — порядок ответа сохраняется', () {
      final json = withDay({'id': 'd', 'day_key': 'k', 'day_number': 1, 'blocks': [
        {'id': 'x', 'block_type': 'single', 'exercises': <Object>[]},
        {'id': 'y', 'block_type': 'single', 'exercises': <Object>[]},
        {'id': 'z', 'block_type': 'single', 'exercises': <Object>[]},
      ]});

      final ids = parse(json).weeks.single.days.single.blocks.map((b) => b.id);

      expect(ids, ['x', 'y', 'z']);
    });
  });

  group('параметры блока: раунды и время', () {
    ProgramBlock parseBlock(Map<String, dynamic> fields) {
      final program = parse(
        withDay({
          'id': 'd',
          'day_key': 'k',
          'day_number': 1,
          'blocks': [
            {
              'id': 'b',
              'block_type': 'intervals',
              'exercises': [
                {'id': '1', 'exercise_name': 'A', 'reps': '10'},
              ],
              ...fields,
            },
          ],
        }),
      );
      return program.weeks.single.days.single.blocks.single;
    }

    test('snake_case: все пять полей', () {
      final block = parseBlock({
        'rounds': 8,
        'duration_sec': 720,
        'time_cap_sec': 900,
        'work_sec': 40,
        'rest_sec': 20,
      });

      expect(block.rounds, 8);
      expect(block.durationSec, 720);
      expect(block.timeCapSec, 900);
      expect(block.workSec, 40);
      expect(block.restSec, 20);
      expect(block.hasParams, isTrue);
    });

    test('camelCase не читается: такого ключа в клиентском API нет', () {
      final block = parseBlock({
        'durationSec': 720,
        'timeCapSec': 900,
        'workSec': 40,
        'restSec': 20,
      });

      expect(block.hasParams, isFalse);
    });

    test('нет ключей, null, ноль и мусор — null, параметров нет', () {
      for (final fields in <Map<String, dynamic>>[
        {},
        {'rounds': null, 'duration_sec': null, 'time_cap_sec': null, 'work_sec': null, 'rest_sec': null},
        {'rounds': 0, 'rest_sec': 0},
        {'rounds': 'много', 'work_sec': {}, 'time_cap_sec': [], 'duration_sec': -5},
      ]) {
        final block = parseBlock(fields);

        expect(block.rounds, isNull, reason: '$fields');
        expect(block.durationSec, isNull, reason: '$fields');
        expect(block.timeCapSec, isNull, reason: '$fields');
        expect(block.workSec, isNull, reason: '$fields');
        expect(block.restSec, isNull, reason: '$fields');
        expect(block.hasParams, isFalse, reason: '$fields');
      }
    });

    test('число любого вида: дробное и строка', () {
      final block = parseBlock({'rounds': 4.0, 'work_sec': '40', 'rest_sec': 20.5});

      expect(block.rounds, 4);
      expect(block.workSec, 40);
      expect(block.restSec, 20);
    });

    test('rest_sec = 0 — без отдыха: остальные параметры на месте', () {
      final block = parseBlock({'rounds': 5, 'work_sec': 30, 'rest_sec': 0});

      expect(block.restSec, isNull);
      expect(block.hasParams, isTrue);
    });

    test('старый формат: параметров у блока нет, sets у упражнений читается', () {
      final program = parse(
        withDay({
          'id': 'd',
          'day_key': 'k',
          'day_number': 1,
          'blocks': [
            {
              'id': 'b',
              'block_type': 'emom',
              'exercises': [
                {'id': '1', 'exercise_name': 'A', 'sets': '10', 'reps': '5'},
              ],
            },
          ],
        }),
      );
      final block = program.weeks.single.days.single.blocks.single;

      expect(block.hasParams, isFalse);
      expect(block.exercises.single.sets, '10');
    });
  });

  group('битые данные не роняют разбор', () {
    test('элементы, не объекты, пропускаются; в лог идёт счётчик, не содержимое', () {
      final json = {
        'assignment': {'assignment_id': 'a', 'program_version_id': 'v', 'completion_cycle_id': 'c'},
        'program': {
          'program_id': 'p',
          'name': 'P',
          'weeks': [
            'секретная строка',
            {
              'id': 'w', 'week_number': 1,
              'days': [
                7,
                {'id': 'd', 'day_key': 'k', 'day_number': 1, 'blocks': [null, 'x']},
              ],
            },
          ],
        },
        'completed_days': ['k', null, {'day_key': 'k'}, {'day_key': ''}, {'x': 1}],
      };

      final parsed = parse(json);

      expect(parsed.weeks, hasLength(1));
      expect(parsed.weeks.single.days, hasLength(1));
      expect(parsed.weeks.single.days.single.isRest, isTrue);
      expect(parsed.completedDayKeys, {'k'});
      final log = loggedMessages().join('\n');
      expect(log, contains('skipped weeks'));
      expect(log, isNot(contains('секретная')));
    });

    test('weeks / days / blocks не списки — пустые', () {
      final json = {
        'assignment': {'assignment_id': 'a', 'program_version_id': 'v', 'completion_cycle_id': 'c'},
        'program': {'program_id': 'p', 'name': 'P', 'weeks': {'a': 1}},
        'completed_days': 'nope',
      };

      final parsed = parse(json);

      expect(parsed.hasProgram, isTrue);
      expect(parsed.weeks, isEmpty);
      expect(parsed.completedDayKeys, isEmpty);
    });

    test('инструкция в 5000 символов сохраняется целиком, управляющие символы убираются', () {
      final long = 'а' * 5000;
      final json = withDay({'id': 'd', 'day_key': 'k', 'day_number': 1, 'blocks': [
        {
          'id': 'b',
          'block_type': 'complex',
          'instruction': long,
          'exercises': [
            {'id': 'e', 'exercise_name': 'A', 'instruction': 'раз\u0000два\nтри'},
          ],
        },
      ]});

      final block = parse(json).weeks.single.days.single.blocks.single;

      expect(block.instruction.length, 5000);
      expect(block.exercises.single.instruction, 'раздва\nтри');
    });

    test('название программы в 1000 символов не обрезается моделью', () {
      final json = withDay({'id': 'd', 'day_key': 'k', 'day_number': 1});
      (json['program']! as Map<String, dynamic>)['name'] = 'Н' * 1000;

      expect(parse(json).program!.name.length, 1000);
    });
  });
}
