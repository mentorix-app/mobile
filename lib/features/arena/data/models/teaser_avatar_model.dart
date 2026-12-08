import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';

abstract final class TeaserAvatarModel {
  static TeaserAvatar fromJson(Map<String, dynamic> json) => TeaserAvatar(
    avatarUrl: ArenaJson.optionalString(json, 'avatar_url'),
    initials: ArenaJson.optionalString(json, 'initials'),
  );
}
