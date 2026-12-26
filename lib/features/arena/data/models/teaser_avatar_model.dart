import 'package:mentorix_app/core/config/avatar_url.dart';
import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';

abstract final class TeaserAvatarModel {
  static TeaserAvatar fromJson(Map<String, dynamic> json) => TeaserAvatar(
    avatarUrl: AvatarUrl.absolute(json['avatar_url']),
    initials: ArenaJson.optionalString(json, 'initials'),
  );
}
