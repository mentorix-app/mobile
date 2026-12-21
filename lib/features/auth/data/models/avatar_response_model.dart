import 'package:mentorix_app/core/config/avatar_url.dart';

abstract final class AvatarResponseModel {
  static String fromJson(Map<String, dynamic> json) {
    final url = AvatarUrl.absolute(json['avatar_url']);
    if (url == null) throw const FormatException('avatar_url is missing');
    return url;
  }
}
