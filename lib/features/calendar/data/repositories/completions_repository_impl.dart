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
    return items;
  }

  @override
  Future<DayCompletion> byId(String completionId) =>
      _dataSource.byId(completionId);
}
