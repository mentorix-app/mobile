import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import '../../helpers/fake_completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/models/day_completion_model.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/completions_by_day.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

void main() {
  group('CalendarDate', () {
    test('ключ и строгий разбор YYYY-MM-DD', () {
      expect(CalendarDate.key(DateTime(2026, 11, 8)), '2026-11-08');
      expect(CalendarDate.parse('2026-11-28'), DateTime(2026, 11, 28));
      expect(CalendarDate.parse('2026-02-30'), isNull);
      expect(CalendarDate.parse('28.11.2026'), isNull);
      expect(CalendarDate.parse(null), isNull);
    });

    test('неделя начинается с понедельника', () {
      // 26.11.2026 — четверг.
      expect(CalendarDate.weekStart(DateTime(2026, 11, 26, 15)), DateTime(2026, 11, 23));
      expect(CalendarDate.weekStart(DateTime(2026, 11, 29)), DateTime(2026, 11, 23));
      expect(CalendarDate.weekStart(DateTime(2026, 11, 30)), DateTime(2026, 11, 30));
    });
  });

  test('отметка ложится на день по местному времени (AC-10.1)', () {
    final local = DateTime(2026, 11, 25, 0, 30);
    final grouped = CompletionsByDay.group([
      DayCompletion(completionId: 'c1', completedAt: local.toUtc()),
    ]);
    expect(grouped.keys.single, DateTime(2026, 11, 25));
  });

  group('DayCompletionModel', () {
    test('разбирает контракт BE-10.1, неизвестные поля не мешают', () {
      final items = DayCompletionModel.listFromJson({
        'items': [
          {
            'completion_id': 'c1',
            'completed_at': '2026-11-21T10:15:00Z',
            'trainer_id': 't1',
            'trainer_display_name': 'Алексей Смирнов',
            'program_name': 'Strength 8 weeks',
            'program_name_ru': 'Сила 8 недель',
            'week_number': 1,
            'day_number': 6,
            'day_key': 'd6',
            'result_text': 'Cindy на одном дыхании',
            'trainer_comment': {'text': 'Супер темп', 'created_at': '2026-11-21T12:00:00Z'},
            'is_current_cycle': true,
            'leaderboard_results': [
              {
                'leaderboard_id': 'l1',
                'title': 'Cindy',
                'score_type': 'rounds_reps',
                'score': {'rounds': 18, 'reps': 7},
                'rank': 2,
                'participants_count': 8,
              },
            ],
            'something_new': {'a': 1},
          },
          {'completed_at': '2026-11-21T10:15:00Z'},
          {
            'completion_id': 'c2',
            'completed_at': '2026-11-20T10:15:00Z',
            'trainer_comment': null,
            'leaderboard_results': null,
          },
        ],
      });

      expect(items, hasLength(2));
      final first = items.first;
      expect(first.trainerComment?.text, 'Супер темп');
      expect(first.canOpenDay, isTrue);
      expect(first.arenaResults.single.rank, 2);
      expect(items.last.awaitsReply, isTrue);
      expect(items.last.arenaResults, isEmpty);
      expect(items.last.canOpenDay, isFalse);
    });
  });

  test('репозиторий кэширует диапазон, force идёт мимо кэша', () async {
    final now = DateTime(2026, 11, 26, 12);
    final source = _CountingSource(FakeCompletionsDataSource(now: () => now, latency: Duration.zero));
    final repo = CompletionsRepositoryImpl(dataSource: source);
    final from = DateTime(2026, 11, 1);
    final to = DateTime(2026, 12, 1);

    final first = await repo.range(from: from, to: to);
    await repo.range(from: from, to: to);
    expect(source.calls, 1);
    await repo.range(from: from, to: to, force: true);
    expect(source.calls, 2);
    expect(first, isNotEmpty);
    // Новые сверху.
    expect(first.first.completedAt.isAfter(first.last.completedAt), isTrue);

    // Новая отметка или другой аккаунт: прежние ответы забыты.
    expect(repo.cachedDay(from), isNotNull);
    repo.clearCache();
    expect(repo.cachedDay(from), isNull);
    await repo.range(from: from, to: to);
    expect(source.calls, 3);
  });

  test('ответ на запрос, ушедший до сброса кэша, в кэш не попадает', () async {
    final source = _GatedSource();
    final repo = CompletionsRepositoryImpl(dataSource: source);
    final from = DateTime(2026, 11, 1);
    final to = DateTime(2026, 12, 1);

    final stale = repo.range(from: from, to: to);
    repo.clearCache();
    source.gate.complete();
    await stale;

    expect(repo.cachedDay(from), isNull);
    await repo.range(from: from, to: to);
    expect(source.calls, 2);
  });
}

class _GatedSource extends FakeCompletionsDataSource {
  _GatedSource() : super(items: const [], latency: Duration.zero);

  final gate = Completer<void>();
  int calls = 0;

  @override
  Future<List<DayCompletion>> range({required DateTime from, required DateTime to}) async {
    if (++calls == 1) await gate.future;
    return const [];
  }
}

class _CountingSource extends FakeCompletionsDataSource {
  _CountingSource(this._inner) : super(items: const []);

  final FakeCompletionsDataSource _inner;
  int calls = 0;

  @override
  Future<List<DayCompletion>> range({required DateTime from, required DateTime to}) {
    calls++;
    return _inner.range(from: from, to: to);
  }
}
