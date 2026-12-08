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

  @override
  Stream<StickerChange> get changes => _changes.stream;

  @override
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  }) => _dataSource.range(from: from, to: to);

  @override
  Future<DaySticker> save(DaySticker sticker, {DaySticker? previous}) async {
    final date = CalendarDate.dateOnly(sticker.date);
    _changes.add(StickerChange(date: date, sticker: sticker));
    try {
      final saved = await _dataSource.put(sticker);
      _changes.add(StickerChange(date: date, sticker: saved));
      return saved;
    } on StickerFailure {
      _changes.add(StickerChange(date: date, sticker: previous));
      rethrow;
    }
  }

  @override
  Future<void> delete(DateTime date, {DaySticker? previous}) async {
    final day = CalendarDate.dateOnly(date);
    _changes.add(StickerChange(date: day));
    try {
      await _dataSource.delete(day);
    } on StickerFailure {
      _changes.add(StickerChange(date: day, sticker: previous));
      rethrow;
    }
  }
}
