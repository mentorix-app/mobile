import 'package:mentorix_app/core/config/api_config.dart';

/// Signed avatar links are cached by the entire URL, including `v`.
abstract final class AvatarUrl {
  static String? absolute(Object? value, {String? baseUrl}) {
    if (value is! String || value.trim().isEmpty) return null;
    final url = value.trim();
    if (url.startsWith('https://') || url.startsWith('http://')) return url;
    final base = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');
    return url.startsWith('/') ? '$base$url' : '$base/$url';
  }
}
