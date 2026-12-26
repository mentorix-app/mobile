import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/network/auth_tokens.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/core/storage/token_storage.dart';
import 'package:mentorix_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mentorix_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mentorix_app/features/auth/data/social/apple_auth_provider.dart';
import 'package:mentorix_app/features/auth/data/social/google_auth_provider.dart';
import 'package:mentorix_app/features/auth/data/storage/pending_apple_name_storage.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/push/data/datasources/push_devices_remote_data_source.dart';
import 'package:mentorix_app/features/push/data/installation_id_storage.dart';
import 'package:mentorix_app/features/push/data/repositories/push_devices_repository_impl.dart';
import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';
import 'package:mentorix_app/features/push/presentation/push_registration_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/push_fakes.dart';
import '../reminders/reminders_test.dart' show FakeScheduler;

/// Настоящие `SessionCubit`, репозитории и датасорсы; подменены HTTP, канал APNs
/// и разрешение.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late FakeHttpAdapter http;
  late FakePushMessaging messaging;
  late FakeScheduler permission;
  late SessionCubit session;
  late PushRegistrationService service;
  late TokenStorage tokens;
  late DateTime now;
  late String language;
  late String userId;

  /// Статус ответа на `PUT` и `DELETE /client/push-devices/...`.
  late int pushStatus;

  bool isPush(RequestOptions r) => r.path.startsWith('/client/push-devices/');

  List<String> calls() => [
    for (final r in http.requests)
      if (isPush(r)) r.method else if (r.path.startsWith('/auth/logout')) r.path,
  ];

  Iterable<RequestOptions> puts() =>
      http.requests.where((r) => isPush(r) && r.method == 'PUT');

  Future<void> settle() => pumpEventQueue(times: 50);

  PushRegistrationService createService() => PushRegistrationService(
    session: session,
    devices: PushDevicesRepositoryImpl(
      remote: PushDevicesRemoteDataSource(
        apiDio: Dio()..httpClientAdapter = http,
      ),
      installationId: InstallationIdStorage(const FlutterSecureStorage()),
      prefs: prefs,
    ),
    messaging: messaging,
    permission: permission,
    scheduler: permission,
    appVersion: '1.0.0',
    languageCode: () => language,
    now: () => now,
    permissionTimeout: const Duration(milliseconds: 10),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime(2026, 12, 26);
    language = 'ru';
    userId = 'user-1';
    pushStatus = 204;
    messaging = FakePushMessaging();
    permission = FakeScheduler();
    http = FakeHttpAdapter((options) async {
      if (isPush(options)) return ResponseBody.fromString('', pushStatus);
      return switch (options.path) {
        ApiEndpoints.authMe => jsonBody({
          'user_id': userId,
          'email': 'user@example.com',
          'name': 'Test',
          'telegram_linked': true,
          'roles': ['client'],
        }),
        ApiEndpoints.clientTrainers => jsonBody({'items': <Object>[]}),
        _ => ResponseBody.fromString('', 204),
      };
    });

    tokens = TokenStorage(const FlutterSecureStorage(), prefs);
    await tokens.ensureFreshInstall();
    await tokens.save(
      const AuthTokens(accessToken: 'a', refreshToken: 'r', userId: 'user-1'),
    );
    session = SessionCubit(
      AuthRepositoryImpl(
        remote: AuthRemoteDataSource(apiDio: Dio()..httpClientAdapter = http),
        tokens: tokens,
        sessionExpired: SessionExpiredNotifier(),
        pendingAppleName: PendingAppleNameStorage(const FlutterSecureStorage()),
        google: GoogleAuthProvider(),
        apple: AppleAuthProvider(),
      ),
      SessionExpiredNotifier(),
      beforeLogout: () => service.beforeLogout(),
    );
    service = createService()..start();
  });

  tearDown(() async {
    await service.dispose();
    await session.close();
  });

  test('запуск с сессией: PUT с телом по контракту', () async {
    await session.start();
    await settle();

    final request = puts().single;
    expect(request.data, {
      'platform': 'ios',
      'apns_environment': 'sandbox',
      'push_token': testApnsToken.value,
      'app_version': '1.0.0',
      'locale': 'ru',
    });
    final id = request.path.split('/').last;
    expect(
      id,
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );
  });

  test('installation_id один и тот же в новом запуске и после выхода', () async {
    await session.start();
    await settle();
    await session.logout();
    await settle();
    await service.dispose();

    await tokens.save(
      const AuthTokens(accessToken: 'a', refreshToken: 'r', userId: 'user-1'),
    );
    service = createService()..start();
    await session.start();
    await settle();

    expect(puts(), hasLength(2));
    expect(puts().map((r) => r.path).toSet(), hasLength(1));
  });

  test('без сессии и без разрешения ничего не отправляется', () async {
    messaging.changeToken(testApnsToken);
    await settle();
    expect(calls(), isEmpty);

    permission.permission = false;
    await session.start();
    await settle();
    expect(messaging.registerCalls, 0);
    expect(calls(), isEmpty);
  });

  test('смена токена, языка и пользователя — новый PUT; без изменений — раз в сутки', () async {
    await session.start();
    await settle();
    await service.sync();
    await settle();
    expect(puts(), hasLength(1));

    messaging.changeToken(
      const ApnsToken(value: 'ff', environment: ApnsEnvironment.production),
    );
    await settle();
    expect(puts(), hasLength(2));
    expect((puts().last.data as Map)['apns_environment'], 'production');

    language = 'en';
    await service.sync();
    await settle();
    expect((puts().last.data as Map)['locale'], 'en');
    expect(puts(), hasLength(3));

    now = now.add(PushRegistrationService.refreshInterval);
    await service.sync();
    await settle();
    expect(puts(), hasLength(4));

    // Привязка Telegram может сменить user_id.
    userId = 'user-2';
    await session.authenticate();
    await settle();
    expect(puts(), hasLength(5));
  });

  test('разрешение выключили в настройках: DELETE при возврате, один раз', () async {
    await session.start();
    await settle();

    permission.permission = false;
    void resume() {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
      }
    }

    resume();
    await settle();
    expect(calls(), ['PUT', 'DELETE']);

    resume();
    await settle();
    expect(calls(), ['PUT', 'DELETE']);

    permission.permission = true;
    resume();
    await settle();
    expect(calls(), ['PUT', 'DELETE', 'PUT']);
  });

  test('iOS не ответила про разрешение: очередь идёт дальше, DELETE нет', () async {
    await session.start();
    await settle();

    permission.silent = true;
    await service.sync();
    expect(calls(), ['PUT']);

    permission
      ..silent = false
      ..permission = false;
    await service.sync();
    expect(calls(), ['PUT', 'DELETE']);
  });

  test('DELETE не прошёл — повторяется в следующий раз', () async {
    await session.start();
    await settle();
    permission.permission = false;
    pushStatus = 503;
    await service.sync();
    pushStatus = 204;
    await service.sync();
    await service.sync();
    expect(calls(), ['PUT', 'DELETE', 'DELETE']);
  });

  test('выход: DELETE раньше /auth/logout, потом телефон не принимает push', () async {
    await session.start();
    await settle();
    await session.logout();
    await settle();

    expect(calls(), ['PUT', 'DELETE', ApiEndpoints.authLogout]);
    expect(messaging.unregisterCalls, 1);
    expect(prefs.getBool(StorageKeys.pushDeviceRegistered), isNull);
  });

  test('выход сразу после смены токена: PUT не обгоняет DELETE', () async {
    await session.start();
    await settle();
    messaging.changeToken(
      const ApnsToken(value: 'ff', environment: ApnsEnvironment.sandbox),
    );
    await session.logout();
    await settle();

    expect(calls().sublist(calls().length - 2), [
      'DELETE',
      ApiEndpoints.authLogout,
    ]);
  });

  test('logout-all: DELETE не отправляется', () async {
    await session.start();
    await settle();
    await session.logoutAll();
    await settle();

    expect(calls(), ['PUT', ApiEndpoints.authLogoutAll]);
    expect(messaging.unregisterCalls, 1);
  });

  test('ошибка сервера не мешает ни запуску, ни выходу', () async {
    pushStatus = 500;
    await session.start();
    await settle();
    expect(session.state, isA<SessionAuthenticated>());

    await session.logout();
    expect(session.state, isA<SessionUnauthenticated>());
    expect(calls(), ['PUT', 'DELETE', ApiEndpoints.authLogout]);
  });

  test('окно разрешения: только если ещё не спрашивали, затем регистрация', () async {
    permission.permission = false;
    await session.start();
    await settle();
    expect(await service.askIfPossible(), isFalse);

    messaging.canAsk = true;
    permission.permission = true;
    expect(await service.askIfPossible(), isTrue);
    await settle();
    expect(calls(), ['PUT']);
  });
}
