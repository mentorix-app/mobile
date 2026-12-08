import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';

/// Поля программы и дня, общие для табло и рейтинга.
abstract final class ArenaProgramDayModel {
  static ArenaProgramDay fromJson(Map<String, dynamic> json) => ArenaProgramDay(
    trainerId: ArenaJson.string(json, 'trainer_id'),
    trainerDisplayName: ArenaJson.string(json, 'trainer_display_name'),
    programId: ArenaJson.string(json, 'program_id'),
    programName: ArenaJson.string(json, 'program_name'),
    programNameRu: ArenaJson.optionalString(json, 'program_name_ru'),
    dayKey: ArenaJson.string(json, 'day_key'),
    weekNumber: ArenaJson.integer(json, 'week_number'),
    dayNumber: ArenaJson.integer(json, 'day_number'),
  );
}
