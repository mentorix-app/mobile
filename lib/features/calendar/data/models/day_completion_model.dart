import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/workout/data/models/json_reading.dart';

/// Разбор элемента BE-10.1 / ответа BE-10.4. Терпимый: неизвестные поля
/// игнорируются, `null` вместо значения даёт значение по умолчанию. Без
/// `completion_id` или `completed_at` отметку не на что положить в календарь —
/// [FormatException], вызывающий её пропускает.
abstract final class DayCompletionModel {
  static DayCompletion fromJson(Map<String, dynamic> json) {
    final id = JsonReading.optionalString(json, 'completion_id');
    final completedAt = JsonReading.dateTime(json, 'completed_at');
    if (id == null || completedAt == null) {
      throw const FormatException('completion without id or completed_at');
    }

    final comment = JsonReading.object(json, 'trainer_comment');
    final commentText = comment == null
        ? ''
        : JsonReading.userText(comment, 'text').trim();

    return DayCompletion(
      completionId: id,
      completedAt: completedAt,
      trainerId: JsonReading.string(json, 'trainer_id'),
      trainerDisplayName: JsonReading.string(json, 'trainer_display_name'),
      programId: JsonReading.string(json, 'program_id'),
      programName: JsonReading.string(json, 'program_name'),
      programNameRu: JsonReading.string(json, 'program_name_ru'),
      weekNumber: JsonReading.integer(json, 'week_number'),
      dayNumber: JsonReading.integer(json, 'day_number'),
      dayKey: JsonReading.string(json, 'day_key'),
      resultText: JsonReading.userText(json, 'result_text'),
      trainerComment: commentText.isEmpty
          ? null
          : CompletionReply(
              text: commentText,
              createdAt: JsonReading.dateTime(comment!, 'created_at'),
            ),
      isCurrentCycle: JsonReading.boolean(json, 'is_current_cycle'),
      arenaResults: [
        for (final item in JsonReading.objects(json, 'leaderboard_results'))
          if (JsonReading.optionalString(item, 'leaderboard_id') != null)
            CompletionArenaResult(
              leaderboardId: JsonReading.optionalString(item, 'leaderboard_id')!,
              title: JsonReading.string(item, 'title'),
              scoreType: JsonReading.string(item, 'score_type'),
              rank: JsonReading.positiveInt(item, 'rank'),
              participantsCount: JsonReading.positiveInt(
                item,
                'participants_count',
              ),
              submittedAt: JsonReading.dateTime(item, 'submitted_at'),
            ),
      ],
    );
  }

  /// Список `items`; элементы без идентификатора пропускаются.
  static List<DayCompletion> listFromJson(Map<String, dynamic> json) {
    final result = <DayCompletion>[];
    for (final item in JsonReading.objects(json, 'items')) {
      try {
        result.add(fromJson(item));
      } on FormatException {
        JsonReading.skip('completions', 'item without id or completed_at');
      }
    }
    return result;
  }
}
