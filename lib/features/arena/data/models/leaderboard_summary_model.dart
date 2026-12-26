import 'package:mentorix_app/core/config/avatar_url.dart';
import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/data/models/arena_program_day_model.dart';
import 'package:mentorix_app/features/arena/data/models/arena_score_model.dart';
import 'package:mentorix_app/features/arena/data/models/teaser_avatar_model.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// Элемент `GET /client/leaderboards`. Без `leaderboard_id` или с неизвестным
/// `score_type` — [FormatException]: такой элемент пропускается.
abstract final class LeaderboardSummaryModel {
  static LeaderboardSummary fromJson(Map<String, dynamic> json) {
    final scoreType = ScoreType.fromWire(json['score_type']);
    if (scoreType == null) throw const FormatException('unknown score_type');
    final myScore = ArenaJson.object(json, 'my_score');

    return LeaderboardSummary(
      leaderboardId: ArenaJson.id(json, 'leaderboard_id'),
      title: ArenaJson.string(json, 'title'),
      scoreType: scoreType,
      blockType: ArenaJson.optionalString(json, 'block_type'),
      day: ArenaProgramDayModel.fromJson(json),
      participantsCount: ArenaJson.integer(json, 'participants_count'),
      submittedCount: ArenaJson.integer(json, 'submitted_count'),
      notSubmittedCount: ArenaJson.integer(json, 'not_submitted_count'),
      lastResultAt: ArenaJson.dateTime(json, 'last_result_at'),
      myStatus: MyLeaderboardStatus.fromWire(json['my_status']),
      myRank: ArenaJson.optionalInt(json, 'my_rank'),
      myScore: myScore == null ? null : ArenaScoreModel.fromJson(myScore),
      myReactionsCount: ArenaJson.integer(json, 'my_reactions_count'),
      top: ArenaJson.each(json, 'top', _top),
      teaserAvatars: ArenaJson.each(
        json,
        'teaser_avatars',
        TeaserAvatarModel.fromJson,
      ),
    );
  }

  static LeaderboardTopEntry _top(Map<String, dynamic> json) =>
      LeaderboardTopEntry(
        rank: ArenaJson.integer(json, 'rank'),
        displayName: ArenaJson.string(json, 'display_name'),
        avatarUrl: AvatarUrl.absolute(json['avatar_url']),
        score: ArenaScoreModel.fromJson(
          ArenaJson.object(json, 'score') ?? const {},
        ),
      );
}
