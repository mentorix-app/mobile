import 'package:flutter_test/flutter_test.dart';
import '../../helpers/fake_completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/day_sheet_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import '../../helpers/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';

void main() {
  final now = DateTime(2026, 11, 26, 12);
  late CompletionsRepositoryImpl completions;
  late StickersRepositoryImpl stickers;

  setUp(() {
    completions = CompletionsRepositoryImpl(
      dataSource: FakeCompletionsDataSource(now: () => now, latency: Duration.zero),
    );
    stickers = StickersRepositoryImpl(
      dataSource: FakeStickersDataSource(now: () => now, latency: Duration.zero),
    );
  });

  test('календарь месяца: отметки, стикеры, вперёд дальше текущего нельзя', () async {
    final cubit = CalendarMonthCubit(completions: completions, stickers: stickers, now: () => now);
    await cubit.load();

    expect(cubit.state.status, LoadStatus.loaded);
    expect(cubit.state.month, DateTime(2026, 11));
    expect(cubit.state.completionsOn(DateTime(2026, 11, 25)), hasLength(1));
    expect(cubit.state.stickers[DateTime(2026, 11, 26)]?.icon, StickerIcon.football);
    expect(cubit.state.canGoNext, isFalse);

    await cubit.next();
    expect(cubit.state.month, DateTime(2026, 11));
    await cubit.previous();
    expect(cubit.state.month, DateTime(2026, 10));
    expect(cubit.state.canGoNext, isTrue);
    await cubit.close();
  });

  test('лист дня видит новый стикер сразу (оптимистично)', () async {
    final cubit = DaySheetCubit(completions: completions, stickers: stickers);
    final day = DateTime(2026, 11, 27);
    await cubit.openDay(day);
    expect(cubit.state.sticker, isNull);
    expect(cubit.state.stickerStatus, LoadStatus.loaded);

    final saving = stickers.save(
      DaySticker(date: day, icon: StickerIcon.run, color: StickerColor.lime, text: 'Бег'),
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.sticker?.text, 'Бег');
    await saving;
    await cubit.close();
  });

  test('лист из push: отметка по id открывает её день', () async {
    final cubit = DaySheetCubit(completions: completions, stickers: stickers);
    await cubit.openCompletion('fake-completion-2');
    expect(cubit.state.date, DateTime(2026, 11, 23));
    expect(cubit.state.completions.single.completionId, 'fake-completion-2');

    await cubit.openCompletion('missing');
    expect(cubit.state.status, LoadStatus.failure);
    await cubit.close();
  });

  test('лист дня: день из кэша месяца открывается сразу, без загрузки', () async {
    final month = CalendarMonthCubit(completions: completions, stickers: stickers, now: () => now);
    await month.load();
    await month.close();

    final cubit = DaySheetCubit(completions: completions, stickers: stickers);
    final states = <LoadStatus>[];
    final sub = cubit.stream.listen((s) => states.add(s.status));
    final opening = cubit.openDay(DateTime(2026, 11, 25));
    // Первое же состояние — уже загруженное, высота листа не прыгает.
    expect(cubit.state.status, LoadStatus.loaded);
    expect(cubit.state.stickerStatus, LoadStatus.loaded);
    expect(cubit.state.completions, hasLength(1));
    await opening;
    expect(states, everyElement(LoadStatus.loaded));
    await sub.cancel();
    await cubit.close();
  });
}
