import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';

/// Блок дня: одно упражнение без группы (`single`) или группа (EMOM, AMRAP, …).
class ProgramBlock extends Equatable {
  const ProgramBlock({
    required this.id,
    required this.type,
    this.instruction = '',
    this.exercises = const [],
    this.rounds,
    this.durationSec,
    this.timeCapSec,
    this.workSec,
    this.restSec,
  });

  final String id;
  final BlockType type;

  /// Инструкция блока; пусто — не показывается.
  final String instruction;

  final List<ProgramExercise> exercises;

  /// Параметры блока (раунды и время). Приходят на уровне блока, `null` — не
  /// задано; какие поля у какого типа, см. `docs/BRAND.md`. Целые больше нуля:
  /// ноль и мусор модель превращает в `null`.
  ///
  /// Число раундов: суперсет, EMOM, For Time, интервалы.
  final int? rounds;

  /// Длительность в секундах: AMRAP.
  final int? durationSec;

  /// Лимит времени в секундах: For Time.
  final int? timeCapSec;

  /// Работа и отдых в секундах: интервалы. `restSec == null` — без отдыха.
  final int? workSec;
  final int? restSec;

  /// Заданы ли параметры блока. Если да, это программа нового формата: у
  /// упражнений группы `sets` нет, а раунды и время — в шапке блока. Если нет —
  /// программа старого формата, где `sets` упражнений ещё несут смысл раундов.
  bool get hasParams =>
      rounds != null ||
      durationSec != null ||
      timeCapSec != null ||
      workSec != null ||
      restSec != null;

  @override
  List<Object?> get props => [
    id,
    type,
    instruction,
    exercises,
    rounds,
    durationSec,
    timeCapSec,
    workSec,
    restSec,
  ];
}
