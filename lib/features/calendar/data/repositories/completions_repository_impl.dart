import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/completions_by_day.dart';
import 'package:mentorix_app/features/calendar/data/datasources/completions_data_source.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';

/// Отметки с кэшем в памяти по диапазону (MOB-10.3: «кэш по месяцам»):
/// листание месяцев туда-обратно не повторяет запрос. `force` — мимо кэша
/// (pull-to-refresh).
class CompletionsRepositoryImpl implements CompletionsRepository {
  CompletionsRepositoryImpl({required CompletionsDataSource dataSource})
    : _dataSource = dataSource;

  final CompletionsDataSource _dataSource;
  final _cache = <String, List<DayCompletion>>{};
  final _ranges = <String, (DateTime, DateTime)>{};

  @override
  Future<List<DayCompletion>> range({
    required DateTime from,
    required DateTime to,
    bool force = false,
  }) async {
    final key = '${from.toUtc().toIso8601String()}|${to.toUtc().toIso8601String()}';
    if (!force) {
      final cached = _cache[key];
      if (cached != null) return cached;
    }
    final items = await _dataSource.range(from: from, to: to);
    _cache[key] = items;
    _ranges[key] = (from, to);
    return items;
  }

  @override
  List<DayCompletion>? cachedDay(DateTime day) {
    final start = CalendarDate.dateOnly(day);
    final end = CalendarDate.addDays(start, 1);
    for (final entry in _ranges.entries) {
      final (from, to) = entry.value;
      if (from.isAfter(start) || to.isBefore(end)) continue;
      return CompletionsByDay.group(_cache[entry.key]!)[start] ?? const [];
    }
    return null;
  }

  @override
  Future<DayCompletion> byId(String completionId) =>
      _dataSource.byId(completionId);
}
