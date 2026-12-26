import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';

/// Параметры `GET /client/health/daily`: обе даты включены, не больше 366 дней.
class HealthRangeRequest {
  const HealthRangeRequest({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  Map<String, String> toQueryParameters() => {
    'from': CalendarDate.key(from),
    'to': CalendarDate.key(to),
  };
}
