import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

/// Источник отметок: сервер (BE-10.1/10.4) или подделка, пока бэкенда нет.
/// Бросает только `CompletionsFailure`.
abstract class CompletionsDataSource {
  Future<List<DayCompletion>> range({
    required DateTime from,
    required DateTime to,
  });

  Future<DayCompletion> byId(String completionId);
}
