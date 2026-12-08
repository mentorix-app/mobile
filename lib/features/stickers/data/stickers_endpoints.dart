import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';

/// Пути BE-6.2…6.4.
///
/// TODO(today): перенести в `ApiEndpoints` после слияния веток v1
/// (docs/spec/decisions-today.md).
abstract final class StickersEndpoints {
  /// `GET` (Bearer) `?from=YYYY-MM-DD&to=YYYY-MM-DD` → `{"items": [...]}`.
  static const stickers = '/client/stickers';

  /// `PUT` `{icon, color, text}` → 200 стикер; `DELETE` → 204.
  static String sticker(DateTime date) =>
      '/client/stickers/${CalendarDate.key(date)}';
}
