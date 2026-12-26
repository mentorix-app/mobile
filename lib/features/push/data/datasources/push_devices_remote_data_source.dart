import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/push/data/models/push_device_request.dart';
import 'package:mentorix_app/features/push/domain/failures/push_failure.dart';

/// Бросает только [PushFailure].
class PushDevicesRemoteDataSource {
  PushDevicesRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  Future<void> put(String installationId, PushDeviceRequest request) => _guard(
    () => _dio.put<Object?>(
      ApiEndpoints.clientPushDevice(installationId),
      data: request.toJson(),
    ),
  );

  Future<void> delete(String installationId) => _guard(
    () => _dio.delete<Object?>(ApiEndpoints.clientPushDevice(installationId)),
  );

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on DioException catch (e, st) {
      AppLogger.dioError(e, st);
      final status = e.response?.statusCode;
      final rejected =
          status != null && status >= 400 && status < 500 && status != 429;
      throw rejected
          ? const PushRejectedFailure()
          : const PushUnavailableFailure();
    }
  }
}
