import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/sticker_rules.dart';

/// Стикеры в памяти, пока BE-6.x не вышли (флаг `TodayDataConfig`). Проверяет
/// те же правила, что сервер: на нарушение — [StickerInvalidFailure].
class FakeStickersDataSource implements StickersDataSource {
  FakeStickersDataSource({
    Map<DateTime, DaySticker>? initial,
    DateTime Function()? now,
    this.latency = const Duration(milliseconds: 250),
  }) : _now = now ?? DateTime.now {
    _items.addAll(initial ?? _sample(_now()));
  }

  final DateTime Function() _now;
  final Duration latency;
  final _items = <DateTime, DaySticker>{};

  /// Если задан — следующий запрос бросает его (для тестов).
  StickerFailure? nextFailure;

  @override
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  }) async {
    await _delay();
    final start = CalendarDate.dateOnly(from);
    final end = CalendarDate.dateOnly(to);
    return [
      for (final sticker in _items.values)
        if (!sticker.date.isBefore(start) && !sticker.date.isAfter(end)) sticker,
    ]..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Future<DaySticker> put(DaySticker sticker) async {
    await _delay();
    final text = StickerRules.normalize(sticker.text);
    if (!StickerRules.isValidText(text) ||
        !StickerRules.isAllowedDate(sticker.date, today: _now())) {
      throw const StickerInvalidFailure();
    }
    final saved = DaySticker(
      date: CalendarDate.dateOnly(sticker.date),
      icon: sticker.icon,
      color: sticker.color,
      text: text,
      modifiedAt: _now().toUtc(),
    );
    _items[saved.date] = saved;
    return saved;
  }

  @override
  Future<void> delete(DateTime date) async {
    await _delay();
    _items.remove(CalendarDate.dateOnly(date));
  }

  Future<void> _delay() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final failure = nextFailure;
    if (failure != null) {
      nextFailure = null;
      throw failure;
    }
  }

  static Map<DateTime, DaySticker> _sample(DateTime now) {
    final today = CalendarDate.dateOnly(now);
    DaySticker at(int days, StickerIcon icon, StickerColor color, String text) {
      final date = CalendarDate.addDays(today, days);
      return DaySticker(date: date, icon: icon, color: color, text: text);
    }

    final items = [
      at(0, StickerIcon.football, StickerColor.yellow, 'Футбол в 20:00, взять бутсы!'),
      at(-2, StickerIcon.birthday, StickerColor.pink, 'ДР у Маши'),
      at(2, StickerIcon.run, StickerColor.lime, 'Бег 8 км с клубом, сбор в 8:30'),
    ];
    return {for (final item in items) item.date: item};
  }
}
