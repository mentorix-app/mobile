import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/reminders/data/models/notification_settings_model.dart';
import 'package:mentorix_app/features/reminders/data/notification_settings_error_mapper.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';

/// Бросает только [NotificationSettingsFailure].
class NotificationSettingsRemoteDataSource {
  NotificationSettingsRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  Future<Map<NotificationCategory, bool>> get() => _guard(
    () => _dio.get<Object?>(ApiEndpoints.clientNotificationSettings),
  );

  Future<Map<NotificationCategory, bool>> put(
    Map<NotificationCategory, bool> categories,
  ) => _guard(
    () => _dio.put<Object?>(
      ApiEndpoints.clientNotificationSettings,
      data: NotificationSettingsModel.toJson(categories),
    ),
  );

  Future<Map<NotificationCategory, bool>> _guard(
    Future<Response<Object?>> Function() action,
  ) async {
    try {
      final data = (await action()).data;
      if (data is Map<String, dynamic>) {
        return NotificationSettingsModel.fromJson(data);
      }
      throw const NotificationSettingsUnknownFailure();
    } on DioException catch (e, st) {
      AppLogger.dioError(e, st);
      throw NotificationSettingsErrorMapper.map(e);
    }
  }
}
