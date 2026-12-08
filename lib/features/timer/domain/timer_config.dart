import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

/// Настройки таймера: режим и параметры, взятые из блока дня (F2).
///
/// Все длительности — в секундах, целые больше нуля или `null` (не задано).
class TimerConfig extends Equatable {
  const TimerConfig({
    required this.mode,
    this.blockId = '',
    this.blockType = BlockType.unknown,
    this.rounds,
    this.durationSec,
    this.timeCapSec,
    this.workSec,
    this.restSec,
  });

  /// Таймер для блока дня. Параметры читаются из полей блока; разбор текста
  /// инструкции не делается (повторов по раундам в API нет).
  factory TimerConfig.fromBlock(ProgramBlock block) => TimerConfig.fromParams(
    type: block.type,
    blockId: block.id,
    rounds: block.rounds,
    durationSec: block.durationSec,
    timeCapSec: block.timeCapSec,
    workSec: block.workSec,
    restSec: block.restSec,
  );

  /// То же по примитивам — для вызова без сущности блока.
  ///
  /// Режим по типу блока (таблица F2):
  /// * `for_time` — секундомер с кэпом `time_cap_sec` и раундами `rounds`;
  /// * `amrap` — обратный отсчёт `duration_sec`; без длительности — секундомер;
  /// * `emom` — минуты; число — `rounds`, иначе `duration_sec / 60`, иначе
  ///   без конца (до «Финиша»);
  /// * `intervals` — работа `work_sec` / отдых `rest_sec` (нет отдыха — 0),
  ///   `rounds` или без конца; без `work_sec` — секундомер;
  /// * `chipper`, `conditioning` — секундомер (кэп, если задан);
  /// * остальные — таймер отдыха (по умолчанию [defaultRestSec]).
  factory TimerConfig.fromParams({
    required BlockType type,
    String blockId = '',
    int? rounds,
    int? durationSec,
    int? timeCapSec,
    int? workSec,
    int? restSec,
  }) {
    int? positive(int? value) => value != null && value > 0 ? value : null;
    rounds = positive(rounds);
    durationSec = positive(durationSec);
    timeCapSec = positive(timeCapSec);
    workSec = positive(workSec);
    restSec = positive(restSec);

    TimerConfig make(TimerMode mode, {int? r, int? d, int? cap, int? w, int? rest}) =>
        TimerConfig(
          mode: mode,
          blockId: blockId,
          blockType: type,
          rounds: r,
          durationSec: d,
          timeCapSec: cap,
          workSec: w,
          restSec: rest,
        );

    switch (type) {
      case BlockType.forTime:
        return make(TimerMode.forTime, r: rounds, cap: timeCapSec);
      case BlockType.amrap:
        return durationSec == null
            ? make(TimerMode.stopwatch, cap: timeCapSec)
            : make(TimerMode.amrap, d: durationSec);
      case BlockType.emom:
        final minutes =
            rounds ??
            (durationSec != null && durationSec >= emomIntervalSec
                ? durationSec ~/ emomIntervalSec
                : null);
        return make(TimerMode.emom, r: minutes);
      case BlockType.intervals:
        return workSec == null
            ? make(TimerMode.stopwatch, cap: timeCapSec)
            : make(TimerMode.intervals, r: rounds, w: workSec, rest: restSec ?? 0);
      case BlockType.chipper:
      case BlockType.conditioning:
        return make(TimerMode.stopwatch, cap: timeCapSec);
      default:
        return make(TimerMode.rest, rest: defaultRestSec);
    }
  }

  /// Длина интервала EMOM.
  static const emomIntervalSec = 60;

  /// Готовые значения таймера отдыха.
  static const restPresets = [60, 90, 120, 180];
  static const defaultRestSec = 90;

  /// Шаг и границы «своего» отдыха.
  static const restStepSec = 15;
  static const restMinSec = 15;
  static const restMaxSec = 600;

  /// Отсчёт перед стартом: 0, 5 или 10 с.
  static const countdownOptions = [0, 5, 10];

  final TimerMode mode;
  final String blockId;
  final BlockType blockType;
  final int? rounds;
  final int? durationSec;
  final int? timeCapSec;
  final int? workSec;

  /// Отдых интервалов или длина таймера отдыха.
  final int? restSec;

  /// Когда таймер кончится сам, в секундах работы; `null` — только «Финиш».
  int? get totalSec => switch (mode) {
    TimerMode.forTime || TimerMode.stopwatch => timeCapSec,
    TimerMode.amrap => durationSec,
    TimerMode.emom => rounds == null ? null : rounds! * emomIntervalSec,
    TimerMode.intervals =>
      rounds == null || workSec == null
          ? null
          : rounds! * workSec! + (rounds! - 1) * (restSec ?? 0),
    TimerMode.rest => restSec,
  };

  /// Таймер отдыха с другой длиной.
  TimerConfig withRest(int seconds) => TimerConfig(
    mode: mode,
    blockId: blockId,
    blockType: blockType,
    rounds: rounds,
    durationSec: durationSec,
    timeCapSec: timeCapSec,
    workSec: workSec,
    restSec: seconds.clamp(restMinSec, restMaxSec),
  );

  Map<String, Object?> toJson() => {
    'mode': mode.key,
    'block_id': blockId,
    'block_type': blockType.key,
    'rounds': rounds,
    'duration_sec': durationSec,
    'time_cap_sec': timeCapSec,
    'work_sec': workSec,
    'rest_sec': restSec,
  };

  /// `null` — сохранённое значение повреждено.
  static TimerConfig? fromJson(Map<String, Object?> json) {
    final mode = TimerMode.fromKey(json['mode'] as String?);
    if (mode == null) return null;
    int? read(String key) {
      final value = json[key];
      return value is int && value > 0 ? value : null;
    }

    return TimerConfig(
      mode: mode,
      blockId: json['block_id'] as String? ?? '',
      blockType: BlockType.fromKey(json['block_type'] as String?),
      rounds: read('rounds'),
      durationSec: read('duration_sec'),
      timeCapSec: read('time_cap_sec'),
      workSec: read('work_sec'),
      restSec: json['rest_sec'] is int ? json['rest_sec'] as int : null,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    blockId,
    blockType,
    rounds,
    durationSec,
    timeCapSec,
    workSec,
    restSec,
  ];
}
