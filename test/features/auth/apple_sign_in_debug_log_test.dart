import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/core/storage/token_storage.dart';
import 'package:mentorix_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mentorix_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mentorix_app/features/auth/data/social/apple_auth_provider.dart';
import 'package:mentorix_app/features/auth/data/social/apple_debug_trace.dart';
import 'package:mentorix_app/features/auth/data/storage/pending_apple_name_storage.dart';
import 'package:mentorix_app/features/auth/domain/entities/social_credential.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/domain/providers/social_auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/talker_capture.dart';

const _identityToken = 'SECRET-apple-identity-token';
const _authCode = 'SECRET-apple-authorization-code';

class _NoGoogle implements SocialAuthProvider {
  @override
  bool get isAvailable => true;

  @override
  Future<SocialCredential> signIn({bool withNonce = false}) async =>
      throw const SocialSignInUnavailableFailure();

  @override
  Future<void> disconnect() async {}
}

/// Вход через Apple пишет в debug-журнал диагностику (`AppleDebugTrace`): что
/// запрошено, что вернул плагин и claims `id_token`. Самого токена, кода
/// авторизации и тела запроса там нет (тело пишет `MaskedTalkerDioLogger`),
/// почта маскируется. Имя по-прежнему уходит в `POST /auth/apple`.
void main() {
  late FakeHttpAdapter adapter;

  /// [pendingName] — имя, сохранённое после прошлой неудачной попытки.
  Future<void> signIn({
    String? givenName,
    String? familyName,
    String? pendingName,
    String? pluginEmail,
    String identityToken = _identityToken,
    TargetPlatform platform = TargetPlatform.iOS,
  }) async {
    FlutterSecureStorage.setMockInitialValues({
      StorageKeys.pendingAppleName: ?pendingName,
    });
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    adapter = FakeHttpAdapter((options) async => jsonBody(tokenJson()));
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;

    final repository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(apiDio: dio),
      tokens: TokenStorage(const FlutterSecureStorage(), prefs),
      sessionExpired: SessionExpiredNotifier(),
      pendingAppleName: PendingAppleNameStorage(const FlutterSecureStorage()),
      google: _NoGoogle(),
      apple: AppleAuthProvider(
        request: ({required scopes, webAuthenticationOptions, nonce, state}) async =>
            AuthorizationCredentialAppleID(
              userIdentifier: 'apple-user',
              givenName: givenName,
              familyName: familyName,
              authorizationCode: _authCode,
              email: pluginEmail,
              identityToken: identityToken,
              state: state,
            ),
        platform: platform,
        serviceId: 'com.test.service',
        redirectUri: 'https://api.test/auth/apple/callback',
      ),
    );

    await repository.signInWithApple();
  }

  List<String> appleLines() =>
      loggedMessages().where((l) => l.startsWith('[mentorix.apple]')).toList();

  setUp(resetTalker);

  tearDown(() => DebugLog.debugModeOverride = null);

  /// JWT без подписи: claims в середине.
  String jwt(Map<String, Object?> claims) =>
      'e30.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll('=', '')}.sig';

  test('Apple отдал имя: оно уходит в тело; журнал показывает, что вернул плагин', () async {
    await signIn(givenName: 'Ivan', familyName: 'Petrov', pluginEmail: 'ivan.petrov@example.com');

    expect(adapter.requests.single.data, {
      'id_token': _identityToken,
      'name': 'Ivan Petrov',
      'nonce': isA<String>(),
    });
    expect(
      appleLines(),
      contains(
        '[mentorix.apple] plugin: email=i***@example.com givenName="Ivan" familyName="Petrov"',
      ),
    );
  });

  test('почта плагина в журнале замаскирована целиком не показывается', () async {
    await signIn(pluginEmail: 'ivan.petrov@example.com');

    expect(loggedMessages().join('\n'), isNot(contains('ivan.petrov')));
  });

  test('имени и почты нет: в журнале null, не пустая строка', () async {
    await signIn();

    expect(
      appleLines(),
      contains('[mentorix.apple] plugin: email=null givenName=null familyName=null'),
    );
    expect((adapter.requests.single.data as Map).containsKey('name'), isFalse);
  });

  test('имя из PendingAppleNameStorage уходит в тело', () async {
    await signIn(pendingName: 'Saved Name');

    expect((adapter.requests.single.data as Map)['name'], 'Saved Name');
  });

  test('запрос: оба scope — email и fullName — на iOS и в веб-потоке Android', () async {
    await signIn();
    expect(
      appleLines(),
      contains('[mentorix.apple] request: platform=iOS flow=native scopes=[email, fullName] nonce=yes'),
    );

    resetTalker();
    await signIn(platform: TargetPlatform.android);
    expect(
      appleLines(),
      contains('[mentorix.apple] request: platform=android flow=web scopes=[email, fullName] nonce=yes'),
    );
  });

  group('claims id_token', () {
    test('email маскируется, email_verified и is_private_email — значение и тип', () async {
      await signIn(
        identityToken: jwt({
          'iss': 'https://appleid.apple.com',
          'email': 'abc123@privaterelay.appleid.com',
          'email_verified': 'true',
          'is_private_email': true,
        }),
      );

      expect(
        appleLines(),
        contains(
          '[mentorix.apple] id_token claims: email=a***@privaterelay.appleid.com '
          'email_verified=true (string) is_private_email=true (bool) '
          'keys=[email, email_verified, is_private_email, iss]',
        ),
      );
      expect(loggedMessages().join('\n'), isNot(contains('abc123')));
    });

    test('email_verified — bool', () async {
      await signIn(identityToken: jwt({'email': 'a@b.c', 'email_verified': false}));

      expect(
        appleLines().join('\n'),
        contains('email_verified=false (bool) is_private_email=absent'),
      );
    });

    test('claims нет — absent, токен не JWT — unreadable', () async {
      await signIn(identityToken: jwt({'sub': 'x'}));
      expect(
        appleLines().join('\n'),
        contains('email=absent email_verified=absent is_private_email=absent keys=[sub]'),
      );

      resetTalker();
      await signIn();
      expect(appleLines(), contains('[mentorix.apple] id_token claims: unreadable'));
    });

    test('самого токена в журнале нет', () async {
      final token = jwt({'email': 'a@b.c'});
      await signIn(identityToken: token);

      expect(loggedMessages().join('\n'), isNot(contains(token)));
      expect(loggedMessages().join('\n'), isNot(contains(token.split('.')[1])));
    });
  });

  test('maskEmail: первый символ и домен; без @ — ***', () {
    expect(AppleDebugTrace.maskEmail('ivan@example.com'), 'i***@example.com');
    expect(AppleDebugTrace.maskEmail('nodomain'), '***');
    expect(AppleDebugTrace.maskEmail('@x.y'), '***');
  });

  test('токены и код авторизации в журнал не попадают', () async {
    await signIn(givenName: 'Ivan', familyName: 'Petrov');

    final all = loggedMessages().join('\n');
    expect(all, isNot(contains(_identityToken)));
    expect(all, isNot(contains(_authCode)));
    expect(all, isNot(contains('new-access')));
    expect(all, isNot(contains('new-refresh')));
    expect(all, isNot(contains('Bearer')));
  });

  test('release: вход работает, а журнала нет вовсе', () async {
    DebugLog.debugModeOverride = false;

    await signIn(givenName: 'Ivan', familyName: 'Petrov');

    expect(loggedMessages(), isEmpty);
    expect((adapter.requests.single.data as Map)['name'], 'Ivan Petrov');
  });
}
