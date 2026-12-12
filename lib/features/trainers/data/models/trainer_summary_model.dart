import 'package:mentorix_app/core/config/api_config.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/workout/data/models/json_reading.dart';

/// Элемент `GET /client/trainers` с полями BE-0.4: `avatar_url` и
/// `program_summary`. Разбор терпимый: неизвестные поля игнорируются, `null`
/// и не тот тип дают значения по умолчанию.
///
/// Ключа `program_summary` нет вовсе (бэкенд ещё без BE-0.4) — статус
/// `unknown`; ключ есть и `null` — `noProgram` (тренер не назначил программу).
abstract final class TrainerSummaryModel {
  /// `null` — у элемента нет `trainer_id`.
  static TrainerSummary? fromJson(Map<String, dynamic> json) {
    final trainerId = JsonReading.optionalString(json, 'trainer_id');
    if (trainerId == null) return null;

    final avatarUrl = absoluteAvatarUrl(
      JsonReading.optionalString(json, 'avatar_url'),
    );
    if (!json.containsKey('program_summary')) {
      return TrainerSummary(trainerId: trainerId, avatarUrl: avatarUrl);
    }

    final summary = JsonReading.object(json, 'program_summary');
    if (summary == null) {
      return TrainerSummary(
        trainerId: trainerId,
        avatarUrl: avatarUrl,
        status: ProgramSummaryStatus.noProgram,
      );
    }

    return TrainerSummary(
      trainerId: trainerId,
      avatarUrl: avatarUrl,
      status: ProgramSummaryStatus.available,
      program: programFromJson(summary),
    );
  }

  /// `avatar_url` приходит относительной подписанной ссылкой (`/…?exp=…&sig=…`,
  /// 24 часа, без токена): склеивается с `API_BASE_URL`. `""` (после обрезки —
  /// `null`) — фото нет, рисуются инициалы. Абсолютная ссылка остаётся как есть.
  static String? absoluteAvatarUrl(String? value, {String? baseUrl}) {
    if (value == null) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final base = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');
    return value.startsWith('/') ? '$base$value' : '$base/$value';
  }

  static ProgramSummary programFromJson(Map<String, dynamic> json) {
    final next = JsonReading.object(json, 'next_day');
    final weekNumber = next == null
        ? null
        : JsonReading.positiveInt(next, 'week_number');
    final dayNumber = next == null
        ? null
        : JsonReading.positiveInt(next, 'day_number');

    return ProgramSummary(
      programId: JsonReading.string(json, 'program_id'),
      name: JsonReading.string(json, 'name').trim(),
      nameRu: JsonReading.string(json, 'name_ru').trim(),
      totalTrainingDays: JsonReading.integer(json, 'total_training_days'),
      completedDays: JsonReading.integer(json, 'completed_days'),
      nextDay: next == null || weekNumber == null || dayNumber == null
          ? null
          : NextProgramDay(
              weekNumber: weekNumber,
              dayNumber: dayNumber,
              dayKey: JsonReading.string(next, 'day_key').trim(),
            ),
      lastCompletedAt: JsonReading.dateTime(json, 'last_completed_at'),
      hasLeaderboardNext: JsonReading.boolean(json, 'has_leaderboard_next'),
    );
  }
}
