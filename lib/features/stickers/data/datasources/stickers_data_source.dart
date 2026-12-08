import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';

/// Источник стикеров: сервер (BE-6.x) или подделка. Бросает только
/// `StickerFailure`.
abstract class StickersDataSource {
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  });

  Future<DaySticker> put(DaySticker sticker);

  Future<void> delete(DateTime date);
}
