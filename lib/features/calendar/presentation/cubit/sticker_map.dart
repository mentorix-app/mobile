import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_change.dart';

/// Новые карты стикеров (а не мутация старой — иначе Equatable-состояние не
/// изменится и экран не перерисуется).
abstract final class StickerMap {
  /// [current] без дат `[from, to]` плюс [fresh].
  static Map<DateTime, DaySticker> merge(
    Map<DateTime, DaySticker> current,
    Iterable<DaySticker> fresh, {
    required DateTime from,
    required DateTime to,
  }) => {
    for (final entry in current.entries)
      if (entry.key.isBefore(from) || entry.key.isAfter(to))
        entry.key: entry.value,
    for (final sticker in fresh) sticker.date: sticker,
  };

  static Map<DateTime, DaySticker> apply(
    Map<DateTime, DaySticker> current,
    StickerChange change,
  ) {
    final sticker = change.sticker;
    return {
      for (final entry in current.entries)
        if (entry.key != change.date) entry.key: entry.value,
      change.date: ?sticker,
    };
  }
}
