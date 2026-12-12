import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/network/auth_interceptor.dart';

/// `GET /app/config` — публичный: без Bearer и без refresh.
class AppConfigRemoteDataSource {
  AppConfigRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  Future<Map<String, dynamic>> fetch() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.appConfig,
      options: Options(extra: {AuthInterceptor.skipAuthKey: true}),
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('app config is not an object');
  }
}
