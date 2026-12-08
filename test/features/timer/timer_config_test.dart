import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

void main() {
  group('TimerConfig.fromBlock', () {
    test('For Time: раунды и кэп', () {
      final config = TimerConfig.fromBlock(
        const ProgramBlock(id: 'b1', type: BlockType.forTime, rounds: 3, timeCapSec: 720),
      );
      expect(config.mode, TimerMode.forTime);
      expect(config.rounds, 3);
      expect(config.totalSec, 720);
      expect(config.blockId, 'b1');
    });

    test('AMRAP с длительностью — обратный отсчёт, без неё — секундомер', () {
      expect(
        TimerConfig.fromParams(type: BlockType.amrap, durationSec: 600).totalSec,
        600,
      );
      expect(
        TimerConfig.fromParams(type: BlockType.amrap).mode,
        TimerMode.stopwatch,
      );
    });

    test('EMOM: раунды или длительность в минутах', () {
      expect(TimerConfig.fromParams(type: BlockType.emom, rounds: 10).totalSec, 600);
      expect(TimerConfig.fromParams(type: BlockType.emom, durationSec: 480).rounds, 8);
      expect(TimerConfig.fromParams(type: BlockType.emom).totalSec, isNull);
    });

    test('Intervals: работа и отдых, последнего отдыха нет', () {
      final config = TimerConfig.fromParams(
        type: BlockType.intervals,
        rounds: 8,
        workSec: 20,
        restSec: 10,
      );
      expect(config.mode, TimerMode.intervals);
      expect(config.totalSec, 8 * 20 + 7 * 10);
    });

    test('Chipper и Conditioning — секундомер', () {
      expect(TimerConfig.fromParams(type: BlockType.chipper).mode, TimerMode.stopwatch);
      expect(
        TimerConfig.fromParams(type: BlockType.conditioning).mode,
        TimerMode.stopwatch,
      );
    });

    test('Сила и прочие — таймер отдыха 90 с', () {
      for (final type in [BlockType.strength, BlockType.single, BlockType.superset]) {
        final config = TimerConfig.fromParams(type: type);
        expect(config.mode, TimerMode.rest);
        expect(config.totalSec, TimerConfig.defaultRestSec);
      }
    });

    test('ноль и отрицательные — как не заданные', () {
      final config = TimerConfig.fromParams(type: BlockType.forTime, timeCapSec: 0, rounds: -1);
      expect(config.timeCapSec, isNull);
      expect(config.rounds, isNull);
    });

    test('свой отдых ограничен 15…600 с', () {
      final rest = TimerConfig.fromParams(type: BlockType.strength);
      expect(rest.withRest(5).restSec, TimerConfig.restMinSec);
      expect(rest.withRest(9999).restSec, TimerConfig.restMaxSec);
    });

    test('JSON туда и обратно', () {
      final config = TimerConfig.fromParams(
        type: BlockType.intervals,
        blockId: 'x',
        rounds: 4,
        workSec: 40,
        restSec: 20,
      );
      expect(TimerConfig.fromJson(config.toJson()), config);
    });
  });
}
