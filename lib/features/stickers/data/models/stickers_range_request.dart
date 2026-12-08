import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';

/// Запрос стикеров за период (BE-6.2, `GET /client/stickers`): границы —
/// календарные даты `YYYY-MM-DD` без времени и пояса.
class StickersRangeRequest {
  const StickersRangeRequest({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  Map<String, dynamic> toQueryParameters() => {
    'from': CalendarDate.key(from),
    'to': CalendarDate.key(to),
  };
}
