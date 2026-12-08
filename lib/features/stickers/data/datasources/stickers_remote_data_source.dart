import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/models/day_sticker_model.dart';
import 'package:mentorix_app/features/stickers/data/models/stickers_range_request.dart';
import 'package:mentorix_app/features/stickers/data/stickers_error_mapper.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';

/// BE-6.2…6.4 через основной `Dio`.
class StickersRemoteDataSource implements StickersDataSource {
  StickersRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  @override
  Future<List<DaySticker>> range({
    required DateTime from,
    required DateTime to,
  }) => _guard(() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.clientStickers,
      queryParameters: StickersRangeRequest(
        from: from,
        to: to,
      ).toQueryParameters(),
    );
    return DayStickerModel.listFromJson(_object(response.data));
  });

  @override
  Future<DaySticker> put(DaySticker sticker) => _guard(() async {
    final response = await _dio.put<Object?>(
      ApiEndpoints.clientSticker(CalendarDate.key(sticker.date)),
      data: DayStickerModel.toPutJson(sticker),
    );
    // Стикер уже сохранён: тело не того вида — оставляем то, что отправили.
    final data = response.data;
    if (data is! Map<String, dynamic>) return sticker;
    try {
      return DayStickerModel.fromJson(data);
    } on FormatException {
      return sticker;
    }
  });

  @override
  Future<void> delete(DateTime date) => _guard(() async {
    await _dio.delete<Object?>(
      ApiEndpoints.clientSticker(CalendarDate.key(date)),
    );
  });

  Map<String, dynamic> _object(Object? data) {
    if (data is Map<String, dynamic>) return data;
    throw const StickerUnknownFailure();
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw StickersErrorMapper.map(e);
    }
  }
}
