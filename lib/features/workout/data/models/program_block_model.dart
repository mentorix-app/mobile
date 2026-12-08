import 'package:mentorix_app/features/workout/data/models/json_reading.dart';
import 'package:mentorix_app/features/workout/data/models/program_exercise_model.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_leaderboard.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

class ProgramBlockModel extends ProgramBlock {
  const ProgramBlockModel({
    required super.id,
    required super.type,
    super.instruction,
    super.exercises,
    super.rounds,
    super.durationSec,
    super.timeCapSec,
    super.workSec,
    super.restSec,
    super.leaderboard,
  });

  /// Незнакомый `block_type` — [BlockType.unknown], экран не падает.
  /// `client_user_ids` и `created_at` не читаются: видимость блоков решает сервер.
  /// Параметры блока (`rounds`, `duration_sec`, `time_cap_sec`, `work_sec`,
  /// `rest_sec`) необязательные: нет ключа, `null`, ноль и мусор — `null`.
  /// `leaderboard` (BE-0.2) — объект или `null`; без `leaderboard_id` — `null`.
  /// У заметки (`note`, F11) упражнения и Арена не читаются, даже если пришли.
  factory ProgramBlockModel.fromJson(Map<String, dynamic> json) {
    final rawType = JsonReading.optionalString(json, 'block_type');
    final type = BlockType.fromKey(rawType);
    if (type == BlockType.unknown) {
      JsonReading.skip('block_type', 'unknown type "${rawType ?? ''}" shown as a generic block');
    }

    final isNote = type.isNote;

    return ProgramBlockModel(
      id: JsonReading.string(json, 'id'),
      type: type,
      instruction: JsonReading.userText(json, 'instruction').trim(),
      exercises: isNote
          ? const []
          : [
              for (final item in JsonReading.objectsBySortOrder(json, 'exercises'))
                ProgramExerciseModel.fromJson(item),
            ],
      rounds: JsonReading.positiveInt(json, 'rounds'),
      durationSec: JsonReading.positiveInt(json, 'duration_sec'),
      timeCapSec: JsonReading.positiveInt(json, 'time_cap_sec'),
      workSec: JsonReading.positiveInt(json, 'work_sec'),
      restSec: JsonReading.positiveInt(json, 'rest_sec'),
      leaderboard: isNote ? null : _leaderboard(json),
    );
  }

  static BlockLeaderboard? _leaderboard(Map<String, dynamic> json) {
    final raw = JsonReading.object(json, 'leaderboard');
    if (raw == null) return null;

    final id = JsonReading.optionalString(raw, 'leaderboard_id');
    if (id == null) {
      JsonReading.skip('leaderboard', 'no leaderboard_id');
      return null;
    }
    return BlockLeaderboard(
      leaderboardId: id,
      title: JsonReading.userText(raw, 'title').trim(),
      scoreType: JsonReading.optionalString(raw, 'score_type') ?? '',
    );
  }
}
