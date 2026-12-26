import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/features/reminders/data/datasources/notification_settings_remote_data_source.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  const body = {
    'trainer_replies': true,
    'program_updates': false,
    'leaderboard_new': true,
    'leaderboard_overtaken': true,
    'leaderboard_reactions': false,
  };

  (NotificationSettingsRemoteDataSource, FakeHttpAdapter) source(
    FakeResponder responder,
  ) {
    final adapter = FakeHttpAdapter(responder);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return (NotificationSettingsRemoteDataSource(apiDio: dio), adapter);
  }

  test('GET читает поля, PUT отправляет все пять', () async {
    final (remote, adapter) = source((_) async => jsonBody(body));
    final categories = await remote.get();
    expect(categories[NotificationCategory.programUpdates], isFalse);
    expect(categories[NotificationCategory.trainerReplies], isTrue);

    await remote.put(categories);
    expect(adapter.requests.last.method, 'PUT');
    expect(adapter.requests.last.path, ApiEndpoints.clientNotificationSettings);
    expect(adapter.requests.last.data, body);
  });

  test('ошибки — по статусу', () async {
    for (final (status, matcher) in [
      (401, isA<NotificationSettingsSessionExpiredFailure>()),
      (429, isA<NotificationSettingsTooManyRequestsFailure>()),
      (503, isA<NotificationSettingsServerUnavailableFailure>()),
      (404, isA<NotificationSettingsUnknownFailure>()),
    ]) {
      final (remote, _) = source(
        (_) async => jsonBody({'code': 'x', 'message': 'y'}, status: status),
      );
      await expectLater(remote.get(), throwsA(matcher));
    }
  });
}
