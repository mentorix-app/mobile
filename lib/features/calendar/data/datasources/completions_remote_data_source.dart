import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/features/calendar/data/completions_error_mapper.dart';
import 'package:mentorix_app/features/calendar/data/datasources/completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/models/completions_range_request.dart';
import 'package:mentorix_app/features/calendar/data/models/day_completion_model.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';

/// BE-10.1 и BE-10.4 через основной `Dio` (Bearer подставляет перехватчик).
class CompletionsRemoteDataSource implements CompletionsDataSource {
  CompletionsRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  @override
  Future<List<DayCompletion>> range({
    required DateTime from,
    required DateTime to,
  }) => _guard(() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.clientCompletions,
      queryParameters: CompletionsRangeRequest(
        from: from,
        to: to,
      ).toQueryParameters(),
    );
    return DayCompletionModel.listFromJson(_object(response.data));
  });

  @override
  Future<DayCompletion> byId(String completionId) => _guard(() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.clientCompletion(completionId),
    );
    try {
      return DayCompletionModel.fromJson(_object(response.data));
    } on FormatException {
      throw const CompletionsUnknownFailure();
    }
  });

  Map<String, dynamic> _object(Object? data) {
    if (data is Map<String, dynamic>) return data;
    throw const CompletionsUnknownFailure();
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw CompletionsErrorMapper.map(e);
    }
  }
}
