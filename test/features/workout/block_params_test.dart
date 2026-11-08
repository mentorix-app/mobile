import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/presentation/block_params.dart';
import 'package:mentorix_app/l10n/generated/app_localizations_en.dart';
import 'package:mentorix_app/l10n/generated/app_localizations_ru.dart';

import '../../helpers/workout_builders.dart';

void main() {
  final en = AppLocalizationsEn();
  final ru = AppLocalizationsRu();

  group('параметры блока по типам', () {
    test('суперсет: раунды', () {
      final b = block(BlockType.superset, rounds: 4);

      expect(blockParams(en, b), ['4 rounds']);
      expect(blockParams(ru, b), ['4 раунда']);
    });

    test('EMOM: раунды', () {
      final b = block(BlockType.emom, rounds: 10);

      expect(blockParams(en, b), ['10 rounds']);
      expect(blockParams(ru, b), ['10 раундов']);
    });

    test('AMRAP: длительность', () {
      final b = block(BlockType.amrap, durationSec: 720);

      expect(blockParams(en, b), ['12 min']);
      expect(blockParams(ru, b), ['12 мин']);
    });

    test('For Time: раунды и лимит, оба необязательные', () {
      expect(
        blockParams(ru, block(BlockType.forTime, rounds: 3, timeCapSec: 900)),
        ['3 раунда', 'лимит 15 мин'],
      );
      expect(
        blockParams(en, block(BlockType.forTime, rounds: 3, timeCapSec: 900)),
        ['3 rounds', 'time cap 15 min'],
      );
      expect(blockParams(ru, block(BlockType.forTime, rounds: 3)), ['3 раунда']);
      expect(blockParams(ru, block(BlockType.forTime, timeCapSec: 900)), ['лимит 15 мин']);
      expect(blockParams(ru, block(BlockType.forTime)), isEmpty);
    });

    test('интервалы: раунды, работа / отдых', () {
      final b = block(BlockType.intervals, rounds: 8, workSec: 40, restSec: 20);

      expect(blockParams(ru, b), ['8 раундов', 'работа 0:40 / отдых 0:20']);
      expect(blockParams(en, b), ['8 rounds', 'work 0:40 / rest 0:20']);
    });

    test('интервалы без отдыха (null или 0 в модели) — только работа', () {
      final b = block(BlockType.intervals, rounds: 8, workSec: 40);

      expect(blockParams(ru, b), ['8 раундов', 'работа 0:40']);
      expect(blockParams(en, b), ['8 rounds', 'work 0:40']);
    });

    test('чиппер и блоки без параметров — пусто', () {
      expect(blockParams(ru, block(BlockType.chipper)), isEmpty);
      for (final type in [
        BlockType.single,
        BlockType.strength,
        BlockType.skillWork,
        BlockType.conditioning,
        BlockType.gymnastics,
        BlockType.weightlifting,
        BlockType.ladder,
        BlockType.deathBy,
        BlockType.complex,
        BlockType.unknown,
      ]) {
        expect(blockParams(en, block(type)), isEmpty, reason: '$type');
      }
    });
  });

  group('плюрали раундов', () {
    test('русский: 1, 2–4, 5–20, 21, 22, 25', () {
      String rounds(int n) => ru.blockRoundsParam(n);

      expect(rounds(1), '1 раунд');
      expect(rounds(2), '2 раунда');
      expect(rounds(4), '4 раунда');
      expect(rounds(5), '5 раундов');
      expect(rounds(11), '11 раундов');
      expect(rounds(21), '21 раунд');
      expect(rounds(22), '22 раунда');
      expect(rounds(100), '100 раундов');
    });

    test('английский: 1 round, остальные rounds', () {
      expect(en.blockRoundsParam(1), '1 round');
      expect(en.blockRoundsParam(2), '2 rounds');
      expect(en.blockRoundsParam(100), '100 rounds');
    });
  });

  group('время', () {
    test('длительность: целые минуты, секунды, минуты и секунды', () {
      expect(formatBlockDuration(ru, 45), '45 сек');
      expect(formatBlockDuration(ru, 60), '1 мин');
      expect(formatBlockDuration(ru, 90), '1 мин 30 сек');
      expect(formatBlockDuration(ru, 900), '15 мин');
      expect(formatBlockDuration(en, 90), '1 min 30 s');
      expect(formatBlockDuration(en, 900), '15 min');
      expect(formatBlockDuration(en, 45), '45 s');
    });

    test('работа и отдых: м:сс', () {
      expect(formatBlockClock(40), '0:40');
      expect(formatBlockClock(5), '0:05');
      expect(formatBlockClock(60), '1:00');
      expect(formatBlockClock(125), '2:05');
      expect(formatBlockClock(3600), '60:00');
    });
  });
}
