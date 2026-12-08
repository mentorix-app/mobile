import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/data/models/trainer_summary_model.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/workout/data/mappers/workout_error_mapper.dart';
import 'package:mentorix_app/features/workout/data/models/json_reading.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';

/// `GET /client/trainers` ради полей BE-0.4. Ошибки разбирает тот же маппер,
/// что и у списка тренеров: эндпоинт общий.
class TrainerSummariesRemoteDataSource implements TrainerSummariesDataSource {
  TrainerSummariesRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  @override
  Future<List<TrainerSummary>> summaries(List<String> trainerIds) async {
    try {
      final response = await _dio.get<Object?>(ApiEndpoints.clientTrainers);
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('response body is not a JSON object');
      }

      return [
        for (final item in JsonReading.objects(data, 'items'))
          ?TrainerSummaryModel.fromJson(item),
      ];
    } on DioException catch (e, st) {
      AppLogger.dioError(e, st);
      throw WorkoutErrorMapper.map(e);
    } on FormatException catch (e, st) {
      AppLogger.error('unexpected trainers response', e, st);
      throw const WorkoutUnknownFailure();
    }
  }
}
