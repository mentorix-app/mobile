import 'dart:convert';

import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Диагностика входа через Apple: только debug (`DebugLog`), в release ничего не
/// пишется и не считается.
///
/// Нужна, чтобы понять, почему имя и почта не приходят: что вернул плагин
/// (`email`, `givenName`, `familyName`) и что лежит в claims `id_token`. Самого
/// токена, кода авторизации и `nonce` здесь нет; почта маскируется
/// ([maskEmail]), имя — персональные данные, допустимые только в debug-журнале.
abstract final class AppleDebugTrace {
  static const _tag = 'mentorix.apple';

  /// Что отправлено Apple: платформа, поток и запрошенные scopes.
  static void request({
    required String platform,
    required bool webFlow,
    required List<AppleIDAuthorizationScopes> scopes,
    required bool withNonce,
  }) {
    if (!DebugLog.enabled) return;
    DebugLog.write(
      _tag,
      'request: platform=$platform flow=${webFlow ? 'web' : 'native'} '
      'scopes=[${scopes.map((s) => s.name).join(', ')}] nonce=${DebugLog.yesNo(withNonce ? 'x' : null)}',
    );
  }

  /// Что вернул плагин и что в claims `id_token`.
  static void response(AuthorizationCredentialAppleID credential) {
    if (!DebugLog.enabled) return;
    DebugLog.write(
      _tag,
      'plugin: email=${_maskedOrNull(credential.email)} '
      'givenName=${DebugLog.quoted(credential.givenName)} '
      'familyName=${DebugLog.quoted(credential.familyName)}',
    );
    DebugLog.write(_tag, describeClaims(credential.identityToken));
  }

  /// Почта без лишнего: первый символ и домен (по домену видно приватную
  /// пересылку `privaterelay.appleid.com`), остальное — `***`.
  static String maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 0) return '***';
    return '${email[0]}***${email.substring(at)}';
  }

  /// Claims `id_token` без самого токена: `email` (маскируется), `email_verified`
  /// и `is_private_email` со значением и типом (Apple присылает то `true`, то
  /// строку `"true"`), а также имена остальных claims. Нечитаемый токен —
  /// `unreadable`.
  static String describeClaims(String? idToken) {
    final claims = decodeClaims(idToken);
    if (claims == null) return 'id_token claims: unreadable';

    final email = claims['email'];
    return 'id_token claims: '
        'email=${email is String ? maskEmail(email) : _absentOrType(claims, 'email')} '
        'email_verified=${_valueWithType(claims, 'email_verified')} '
        'is_private_email=${_valueWithType(claims, 'is_private_email')} '
        'keys=[${(claims.keys.toList()..sort()).join(', ')}]';
  }

  /// Тело (payload) JWT как объект; не JWT, не base64url или не JSON — `null`.
  static Map<String, dynamic>? decodeClaims(String? idToken) {
    if (idToken == null) return null;
    final parts = idToken.split('.');
    if (parts.length != 3) return null;

    try {
      final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final decoded = jsonDecode(json);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static String? _maskedOrNull(String? email) =>
      email == null || email.isEmpty ? null : maskEmail(email);

  static String _absentOrType(Map<String, dynamic> claims, String key) =>
      claims.containsKey(key) ? '${claims[key].runtimeType}' : 'absent';

  static String _valueWithType(Map<String, dynamic> claims, String key) {
    if (!claims.containsKey(key)) return 'absent';
    final value = claims[key];
    final type = switch (value) {
      bool() => 'bool',
      String() => 'string',
      null => 'null',
      _ => value.runtimeType.toString(),
    };
    return '$value ($type)';
  }
}
