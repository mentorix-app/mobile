import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/app_update/domain/app_version.dart';
import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/data/models/trainer_summary_model.dart';
import 'package:mentorix_app/features/trainers/data/repositories/trainer_summaries_repository_impl.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';


class _Source implements TrainerSummariesDataSource {
  _Source(this.items);

  final List<TrainerSummary> items;

  @override
  Future<List<TrainerSummary>> summaries(List<String> trainerIds) async => items;
}

void main() {
  group('TrainerSummaryModel (BE-0.4)', () {
    test('полная сводка', () {
      final summary = TrainerSummaryModel.fromJson({
        'trainer_id': 't1',
        'avatar_url': 'https://cdn.test/a.jpg',
        'program_summary': {
          'program_id': 'p1',
          'name': 'Strength',
          'name_ru': 'Сила',
          'total_training_days': 32,
          'completed_days': 6,
          'next_day': {'week_number': 2, 'day_number': 3, 'day_key': 'k'},
          'last_completed_at': '2026-12-07T10:00:00Z',
          'has_leaderboard_next': true,
          'unknown_field': [1, 2],
        },
      })!;

      expect(summary.status, ProgramSummaryStatus.available);
      expect(summary.avatarUrl, 'https://cdn.test/a.jpg');
      expect(summary.program!.completedDays, 6);
      expect(summary.program!.nextDay!.weekNumber, 2);
      expect(summary.program!.hasLeaderboardNext, isTrue);
      expect(summary.program!.lastCompletedAt, isNotNull);
      expect(summary.program!.progress, closeTo(6 / 32, 1e-9));
    });

    test('program_summary: null — программы нет; ключа нет — неизвестно', () {
      expect(
        TrainerSummaryModel.fromJson({
          'trainer_id': 't1',
          'program_summary': null,
        })!.status,
        ProgramSummaryStatus.noProgram,
      );
      expect(
        TrainerSummaryModel.fromJson({'trainer_id': 't1'})!.status,
        ProgramSummaryStatus.unknown,
      );
    });

    test('мусор не роняет разбор; без trainer_id — null', () {
      final summary = TrainerSummaryModel.fromJson({
        'trainer_id': 't1',
        'avatar_url': 5,
        'program_summary': {'total_training_days': 'x', 'next_day': 'bad'},
      })!;
      expect(summary.avatarUrl, isNull);
      expect(summary.program!.totalTrainingDays, 0);
      expect(summary.program!.nextDay, isNull);
      expect(summary.program!.progress, 0);
      expect(TrainerSummaryModel.fromJson({'name': 'x'}), isNull);
    });
  });

  test('сводки только из ответа: тренера нет в ответе — unknown, программы не грузятся', () async {
    final repository = TrainerSummariesRepositoryImpl(
      _Source(const [
        TrainerSummary(trainerId: 'aziz', status: ProgramSummaryStatus.noProgram),
      ]),
    );

    final result = await repository.summaries(['aziz', 'ivan']);

    expect(result['aziz']!.status, ProgramSummaryStatus.noProgram);
    expect(result['ivan']!.status, ProgramSummaryStatus.unknown);
  });

  test('avatar_url: относительная ссылка склеивается с API_BASE_URL', () {
    String? url(String? v) =>
        TrainerSummaryModel.absoluteAvatarUrl(v, baseUrl: 'https://api.test/');
    expect(url('/files/a.jpg?exp=1&sig=x'), 'https://api.test/files/a.jpg?exp=1&sig=x');
    expect(url('https://cdn.test/a.jpg'), 'https://cdn.test/a.jpg');
    expect(url(null), isNull);
    final summary = TrainerSummaryModel.fromJson({'trainer_id': 't', 'avatar_url': ''})!;
    expect(summary.avatarUrl, isNull);
  });

  test('compareVersions и isUpdateRequired', () {
    expect(compareVersions('1.10.0', '1.9.9'), 1);
    expect(compareVersions('1.0.0+5', '1.0.0'), 0);
    expect(compareVersions('abc', '0.0.0'), 0);
    expect(isUpdateRequired(current: '1.0.0', minimum: '1.0.1'), isTrue);
    expect(isUpdateRequired(current: '1.0.0', minimum: ''), isFalse);
    expect(isUpdateRequired(current: '1.2.0', minimum: '1.0.0'), isFalse);
  });
}
