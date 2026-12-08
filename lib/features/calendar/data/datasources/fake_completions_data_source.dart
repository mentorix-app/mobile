import 'package:mentorix_app/features/calendar/data/datasources/completions_data_source.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';

/// Отметки без сервера, пока BE-10.1/10.4 не вышли (флаг `TodayDataConfig`).
/// Набор — по контракту спеки: несколько отметок за последние недели, одна
/// ждёт ответа тренера, одна с результатом Арены.
class FakeCompletionsDataSource implements CompletionsDataSource {
  FakeCompletionsDataSource({
    List<DayCompletion>? items,
    DateTime Function()? now,
    this.latency = const Duration(milliseconds: 300),
  }) : _items = items ?? _sample((now ?? DateTime.now)());

  final List<DayCompletion> _items;
  final Duration latency;

  @override
  Future<List<DayCompletion>> range({
    required DateTime from,
    required DateTime to,
  }) async {
    await Future<void>.delayed(latency);
    return [
      for (final item in _items)
        if (!item.completedAt.isBefore(from.toUtc()) &&
            item.completedAt.isBefore(to.toUtc()))
          item,
    ]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  }

  @override
  Future<DayCompletion> byId(String completionId) async {
    await Future<void>.delayed(latency);
    for (final item in _items) {
      if (item.completionId == completionId) return item;
    }
    throw const CompletionsNotFoundFailure();
  }

  static List<DayCompletion> _sample(DateTime now) {
    DateTime at(int daysAgo, int hour) =>
        DateTime(now.year, now.month, now.day - daysAgo, hour, 15).toUtc();

    DayCompletion item(
      int n, {
      required int daysAgo,
      required int week,
      required int day,
      String? reply,
      bool current = true,
      List<CompletionArenaResult> arena = const [],
    }) => DayCompletion(
      completionId: 'fake-completion-$n',
      completedAt: at(daysAgo, 18),
      trainerId: 'fake-trainer-1',
      trainerDisplayName: 'Алексей Смирнов',
      programId: 'fake-program-1',
      programName: 'Strength 8 weeks',
      programNameRu: 'Сила 8 недель',
      weekNumber: week,
      dayNumber: day,
      dayKey: 'fake-day-$week-$day',
      resultText: 'Всё по плану, последние подходы тяжело.',
      trainerComment: reply == null
          ? null
          : CompletionReply(text: reply, createdAt: at(daysAgo, 21)),
      isCurrentCycle: current,
      arenaResults: arena,
    );

    return [
      item(1, daysAgo: 1, week: 2, day: 2),
      item(2, daysAgo: 3, week: 2, day: 1, reply: 'Отлично! Дальше 72,5'),
      item(
        3,
        daysAgo: 6,
        week: 1,
        day: 6,
        reply: 'Супер темп',
        arena: [
          CompletionArenaResult(
            leaderboardId: 'fake-arena-1',
            title: 'Cindy',
            scoreType: 'rounds_reps',
            rank: 2,
            participantsCount: 8,
            submittedAt: at(6, 18),
          ),
        ],
      ),
      item(4, daysAgo: 9, week: 1, day: 3, reply: 'Хорошо'),
      item(5, daysAgo: 12, week: 1, day: 1, reply: 'Начали!', current: false),
    ];
  }
}
