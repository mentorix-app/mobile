import 'package:mentorix_app/core/config/avatar_url.dart';
import 'package:mentorix_app/features/auth/domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.userId,
    required super.email,
    required super.name,
    required super.telegramLinked,
    super.avatarUrl,
    super.createdAt,
    super.roles,
  });

  /// `email` и `name` могут быть пустой строкой, неизвестные поля игнорируются.
  /// `user_id` — UUID строкой; без него профиль бессмыслен — [FormatException].
  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final userId = json['user_id'];
    if (userId is! String || userId.isEmpty) {
      throw const FormatException('user_id is missing');
    }

    final email = json['email'];
    final name = json['name'];
    final createdAt = json['created_at'];
    final roles = json['roles'];

    return UserProfileModel(
      userId: userId,
      email: email is String ? email : '',
      name: name is String ? name : '',
      telegramLinked: json['telegram_linked'] == true,
      avatarUrl: AvatarUrl.absolute(json['avatar_url']) ?? '',
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
      roles: roles is List ? roles.whereType<String>().toList() : const [],
    );
  }
}
