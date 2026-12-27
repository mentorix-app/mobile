import 'dart:async';

import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_change.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';

/// Стикеры с оптимистичным сохранением (MOB-6.6): изменение уходит в [changes]
/// сразу, ответ сервера его уточняет, ошибка откатывает к прежнему виду.
class StickersRepositoryImpl implements StickersRepository {
  StickersRepositoryImpl({required StickersDataSource dataSource})
    : _dataSource = dataSource;

  final StickersDataSource _dataSource;
  final _changes = StreamController<StickerChange>.broadcast();
  final _covered = <(DateTime, DateTime)>[];
  final _byDay = <DateTime, DaySticker>{};

  @override
  Stream<StickerChange> get changes => _changes.stream;

  @override
  void clearCache() {
    _covered.clear();
    _byDay.clear();
  }

  @override
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  }) async {
    final items = await _dataSource.range(from: from, to: to);
    final first = CalendarDate.dateOnly(from);
    final last = CalendarDate.dateOnly(to);
    _byDay.removeWhere((day, _) => !day.isBefore(first) && !day.isAfter(last));
    for (final item in items) {
      _byDay[CalendarDate.dateOnly(item.date)] = item;
    }
    _covered.add((first, last));
    return items;
  }

  @override
  ({DaySticker? sticker})? cachedDay(DateTime day) {
    final date = CalendarDate.dateOnly(day);
    final covered = _covered.any(
      (range) => !range.$1.isAfter(date) && !range.$2.isBefore(date),
    );
    return covered ? (sticker: _byDay[date]) : null;
  }

  void _remember(StickerChange change) {
    final sticker = change.sticker;
    if (sticker == null) {
      _byDay.remove(change.date);
    } else {
      _byDay[change.date] = sticker;
    }
    _changes.add(change);
  }

  @override
  Future<DaySticker> save(DaySticker sticker, {DaySticker? previous}) async {
    final date = CalendarDate.dateOnly(sticker.date);
    _remember(StickerChange(date: date, sticker: sticker));
    try {
      final saved = await _dataSource.put(sticker);
      _remember(StickerChange(date: date, sticker: saved));
      return saved;
    } on StickerFailure {
      _remember(StickerChange(date: date, sticker: previous));
      rethrow;
    }
  }

  @override
  Future<void> delete(DateTime date, {DaySticker? previous}) async {
    final day = CalendarDate.dateOnly(date);
    _remember(StickerChange(date: day));
    try {
      await _dataSource.delete(day);
    } on StickerFailure {
      _remember(StickerChange(date: day, sticker: previous));
      rethrow;
    }
  }
}
