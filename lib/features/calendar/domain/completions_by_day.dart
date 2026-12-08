import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

/// Раскладка отметок по дням календаря устройства (R-10.2): отметка в 00:30 по
/// местному времени попадает на свой день, а не на вчерашний по UTC (AC-10.1).
abstract final class CompletionsByDay {
  static Map<DateTime, List<DayCompletion>> group(
    Iterable<DayCompletion> completions,
  ) {
    final result = <DateTime, List<DayCompletion>>{};
    for (final completion in completions) {
      final day = CalendarDate.dateOnly(completion.completedAt.toLocal());
      (result[day] ??= []).add(completion);
    }
    return result;
  }

  /// [current] без дней из `[from, to)` плюс [fresh]: перезагруженный диапазон
  /// заменяет старый целиком (удалённая отметка не остаётся висеть).
  static Map<DateTime, List<DayCompletion>> merge(
    Map<DateTime, List<DayCompletion>> current,
    Iterable<DayCompletion> fresh, {
    required DateTime from,
    required DateTime to,
  }) => {
    for (final entry in current.entries)
      if (entry.key.isBefore(from) || !entry.key.isBefore(to))
        entry.key: entry.value,
    ...group(fresh),
  };
}
