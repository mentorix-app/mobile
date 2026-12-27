import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_change.dart';

/// Стикеры на даты (F6). Бросает только `StickerFailure`.
abstract class StickersRepository {
  /// Диапазон одного запроса (BE-6.2), как у отметок.
  static const maxRangeDays = 93;

  /// Стикеры с [from] по [to] включительно (даты календаря).
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  });

  /// Стикер дня из уже загруженного диапазона. `null` — день не покрыт кэшем;
  /// запись с `sticker == null` — день известен, стикера нет.
  ({DaySticker? sticker})? cachedDay(DateTime day);

  /// Создать или заменить. Изменение уходит в [changes] сразу, до ответа
  /// сервера; при ошибке — откат к [previous].
  Future<DaySticker> save(DaySticker sticker, {DaySticker? previous});

  /// Отклеить; при ошибке — откат к [previous].
  Future<void> delete(DateTime date, {DaySticker? previous});

  /// Изменения стикеров для экранов, которые их показывают.
  Stream<StickerChange> get changes;

  /// Забыть загруженное: сменился аккаунт.
  void clearCache();
}
