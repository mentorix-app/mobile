import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/workout/data/models/json_reading.dart';

/// JSON стикера (BE-6.2, BE-6.3). Без даты стикер некуда положить —
/// [FormatException]; неизвестные `icon`/`color` — значения по умолчанию.
abstract final class DayStickerModel {
  static DaySticker fromJson(Map<String, dynamic> json) {
    final date = CalendarDate.parse(JsonReading.optionalString(json, 'date'));
    if (date == null) throw const FormatException('sticker without date');

    return DaySticker(
      date: date,
      icon: StickerIcon.fromKey(JsonReading.optionalString(json, 'icon')),
      color: StickerColor.fromKey(JsonReading.optionalString(json, 'color')),
      text: JsonReading.userText(json, 'text'),
      modifiedAt: JsonReading.dateTime(json, 'modified_at'),
    );
  }

  static List<DaySticker> listFromJson(Map<String, dynamic> json) {
    final result = <DaySticker>[];
    for (final item in JsonReading.objects(json, 'items')) {
      try {
        result.add(fromJson(item));
      } on FormatException {
        JsonReading.skip('stickers', 'item without date');
      }
    }
    return result;
  }

  /// Тело `PUT /client/stickers/{date}`.
  static Map<String, dynamic> toPutJson(DaySticker sticker) => {
    'icon': sticker.icon.key,
    'color': sticker.color.key,
    'text': sticker.text,
  };
}
