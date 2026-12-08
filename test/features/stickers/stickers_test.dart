import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/stickers/data/datasources/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/models/day_sticker_model.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_change.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/sticker_rules.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_cubit.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_state.dart';

void main() {
  final now = DateTime(2026, 11, 26, 12);
  final day = DateTime(2026, 11, 28);

  test('правила: длина в кодовых точках, пустой текст, дата не дальше 366 дней', () {
    expect(StickerRules.length('🏃🏃'), 2);
    expect(StickerRules.isValidText('   '), isFalse);
    expect(StickerRules.isValidText('а' * 200), isTrue);
    expect(StickerRules.isValidText('а' * 201), isFalse);
    expect(StickerRules.isAllowedDate(DateTime(2027, 11, 27), today: now), isTrue);
    expect(StickerRules.isAllowedDate(DateTime(2027, 11, 28), today: now), isFalse);
  });

  test('модель: ключи API, неизвестные icon/color — по умолчанию', () {
    final sticker = DayStickerModel.fromJson({
      'date': '2026-11-28',
      'icon': 'kayak',
      'color': 'orange',
      'text': 'Бег',
      'extra': true,
    });
    expect(sticker.date, day);
    expect(sticker.icon, StickerIcon.sparkles);
    expect(sticker.color, StickerColor.yellow);
    expect(
      DayStickerModel.toPutJson(
        DaySticker(date: day, icon: StickerIcon.run, color: StickerColor.lime, text: 'x'),
      ),
      {'icon': 'run', 'color': 'lime', 'text': 'x'},
    );
    expect(() => DayStickerModel.fromJson({'icon': 'run'}), throwsFormatException);
  });

  test('сохранение оптимистичное, ошибка откатывает', () async {
    final source = FakeStickersDataSource(initial: const {}, now: () => now, latency: Duration.zero);
    final repo = StickersRepositoryImpl(dataSource: source);
    final changes = <StickerChange>[];
    final sub = repo.changes.listen(changes.add);

    source.nextFailure = const StickerNetworkFailure();
    await expectLater(
      repo.save(DaySticker(date: day, icon: StickerIcon.run, color: StickerColor.lime, text: 'Бег')),
      throwsA(isA<StickerNetworkFailure>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(changes.map((c) => c.sticker?.text), ['Бег', null]);
    await sub.cancel();
  });

  test('редактор: без сети — остаётся открытым с ошибкой; успех — saved', () async {
    final source = FakeStickersDataSource(initial: const {}, now: () => now, latency: Duration.zero);
    final repo = StickersRepositoryImpl(dataSource: source);
    final cubit = StickerEditorCubit(repository: repo, date: day);
    expect(cubit.state.icon, StickerIcon.sparkles);
    expect(cubit.state.color, StickerColor.yellow);

    cubit.selectIcon(StickerIcon.run);
    source.nextFailure = const StickerNetworkFailure();
    await cubit.save('  Бег 8 км  ');
    expect(cubit.state.status, StickerEditorStatus.editing);
    expect(cubit.state.failure, isA<StickerNetworkFailure>());

    await cubit.save('Бег 8 км');
    expect(cubit.state.status, StickerEditorStatus.saved);
    final saved = await repo.range(from: day, to: day);
    expect(saved.single.text, 'Бег 8 км');
    expect(saved.single.icon, StickerIcon.run);

    await cubit.save('   ');
    await cubit.close();
  });

  test('редактор: «Отклеить» только у существующего', () async {
    final existing = DaySticker(date: day, icon: StickerIcon.run, color: StickerColor.sky, text: 'Бег');
    final source = FakeStickersDataSource(initial: {day: existing}, now: () => now, latency: Duration.zero);
    final repo = StickersRepositoryImpl(dataSource: source);
    final cubit = StickerEditorCubit(repository: repo, date: day, existing: existing);
    expect(cubit.state.color, StickerColor.sky);
    await cubit.delete();
    expect(cubit.state.status, StickerEditorStatus.deleted);
    expect(await repo.range(from: day, to: day), isEmpty);
    await cubit.close();
  });
}
