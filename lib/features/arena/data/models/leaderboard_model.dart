import 'package:mentorix_app/core/config/avatar_url.dart';
import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/data/models/arena_program_day_model.dart';
import 'package:mentorix_app/features/arena/data/models/arena_score_model.dart';
import 'package:mentorix_app/features/arena/data/models/teaser_avatar_model.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_block.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/my_leaderboard_result.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// `GET /client/leaderboards/{id}` и рейтинг в ответе `PUT …/result`.
abstract final class LeaderboardModel {
  static Leaderboard fromJson(Map<String, dynamic> json) {
    final scoreType = ScoreType.fromWire(json['score_type']);
    if (scoreType == null) throw const FormatException('unknown score_type');
    final myResult = ArenaJson.object(json, 'my_result');

    return Leaderboard(
      leaderboardId: ArenaJson.id(json, 'leaderboard_id'),
      title: ArenaJson.string(json, 'title'),
      scoreType: scoreType,
      day: ArenaProgramDayModel.fromJson(json),
      block: _block(ArenaJson.object(json, 'block') ?? const {}),
      participantsCount: ArenaJson.integer(json, 'participants_count'),
      submittedCount: ArenaJson.integer(json, 'submitted_count'),
      notSubmittedCount: ArenaJson.integer(json, 'not_submitted_count'),
      locked: ArenaJson.boolean(json, 'locked'),
      teaserAvatars: ArenaJson.each(
        json,
        'teaser_avatars',
        TeaserAvatarModel.fromJson,
      ),
      myResult: myResult == null ? null : _myResult(myResult),
      entries: ArenaJson.each(json, 'entries', entryFromJson),
    );
  }

  static LeaderboardEntry entryFromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        rank: ArenaJson.integer(json, 'rank'),
        resultId: ArenaJson.id(json, 'result_id'),
        userId: ArenaJson.optionalString(json, 'user_id'),
        displayName: ArenaJson.string(json, 'display_name'),
        avatarUrl: AvatarUrl.absolute(json['avatar_url']),
        score: ArenaScoreModel.fromJson(
          ArenaJson.object(json, 'score') ?? const {},
        ),
        isMe: ArenaJson.boolean(json, 'is_me'),
        reactionsCount: ArenaJson.integer(json, 'reactions_count'),
        reactedByMe: ArenaJson.boolean(json, 'reacted_by_me'),
      );

  static LeaderboardBlock _block(Map<String, dynamic> json) => LeaderboardBlock(
    blockType: ArenaJson.optionalString(json, 'block_type'),
    rounds: _positive(json, 'rounds'),
    timeCapSec: _positive(json, 'time_cap_sec'),
    durationSec: _positive(json, 'duration_sec'),
    instruction: ArenaJson.optionalString(json, 'instruction'),
  );

  /// `0` и отрицательное — «не задано».
  static int? _positive(Map<String, dynamic> json, String key) {
    final value = ArenaJson.optionalInt(json, key);
    return value != null && value > 0 ? value : null;
  }

  static MyLeaderboardResult _myResult(Map<String, dynamic> json) {
    final hidden = ArenaJson.object(json, 'hidden');
    return MyLeaderboardResult(
      resultId: ArenaJson.string(json, 'result_id'),
      rank: ArenaJson.optionalInt(json, 'rank'),
      score: ArenaScoreModel.fromJson(
        ArenaJson.object(json, 'score') ?? const {},
      ),
      note: ArenaJson.string(json, 'note'),
      hidden: hidden == null
          ? null
          : ResultHidden(
              hiddenAt: ArenaJson.dateTime(hidden, 'hidden_at'),
              reason: ArenaJson.string(hidden, 'reason'),
            ),
      submittedAt: ArenaJson.dateTime(json, 'submitted_at'),
      modifiedAt: ArenaJson.dateTime(json, 'modified_at'),
    );
  }
}
