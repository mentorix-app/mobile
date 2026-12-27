import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

/// Отметки атлета по всем тренерам. Бросает только `CompletionsFailure`.
abstract class CompletionsRepository {
  /// Максимальный диапазон одного запроса (BE-10.1).
  static const maxRangeDays = 93;

  /// Отметки в `[from, to)`, новые сверху. Границы — моменты времени; день
  /// календаря считает вызывающий. [force] — мимо кэша по диапазону.
  Future<List<DayCompletion>> range({
    required DateTime from,
    required DateTime to,
    bool force = false,
  });

  /// Отметки дня из уже загруженного диапазона; `null`, если день не покрыт
  /// кэшем. Без сети: лист дня открывается сразу с данными.
  List<DayCompletion>? cachedDay(DateTime day);

  /// Одна отметка (push «Тренер ответил», S-32).
  Future<DayCompletion> byId(String completionId);

  /// Забыть загруженное: появилась новая отметка или сменился аккаунт.
  void clearCache();
}
