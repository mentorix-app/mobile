import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/features/calendar/data/models/completions_range_request.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/data/models/stickers_range_request.dart';

/// Ответ API, снятый для `docs/samples/`: путь, статус и тело как пришло.
class DebugSample {
  const DebugSample({
    required this.path,
    required this.status,
    required this.body,
  });

  final String path;
  final int? status;

  /// Тело ответа: JSON с отступами, если разобрался, иначе строка как есть.
  final String body;
}

/// Одноразовый инструмент разработчика: достаёт сырые ответы клиентского API,
/// чтобы сохранить их образцами в `docs/samples/`. Секреты и личные данные в
/// образцах заменяет человек, прежде чем класть файл в репозиторий.
///
/// Только debug: экран, который его вызывает, в release не показывается.
class DebugSampleFetcher {
  DebugSampleFetcher(this._dio);

  /// `Dio` с `AuthInterceptor`: Bearer и refresh подставляет он.
  final Dio _dio;

  Future<DebugSample> trainers() => _get(ApiEndpoints.clientTrainers);

  /// Программа первого тренера из `GET /client/trainers`. Нет тренеров —
  /// образец с пустым телом и без статуса.
  Future<DebugSample> program() => _forFirstTrainer(
    ApiEndpoints.clientTrainerProgram,
  );

  /// Статистика у первого тренера из `GET /client/trainers`
  /// (`GET /client/trainers/{id}/analytics`): прогресс, активность и последние
  /// отметки с ответами тренера. В теле личные тексты — перед коммитом в
  /// `docs/samples/` их заменяет человек.
  Future<DebugSample> analytics() => _forFirstTrainer(
    ApiEndpoints.clientTrainerAnalytics,
  );

  /// `GET /app/config` (F8), без токена.
  Future<DebugSample> appConfig() => _get(ApiEndpoints.appConfig);

  /// `GET /client/completions` за последние 30 дней (F10).
  Future<DebugSample> completions() => _get(
    ApiEndpoints.clientCompletions,
    query: CompletionsRangeRequest(from: _today(-30), to: _today(1))
        .toQueryParameters(),
  );

  /// `GET /client/completions/{id}` для самой свежей отметки за 30 дней.
  Future<DebugSample> completion() async {
    final list = await completions();
    final id = _firstString(list.body, 'items', 'completion_id');
    if (id == null) {
      return DebugSample(
        path: list.path,
        status: null,
        body: 'no completions in the last 30 days',
      );
    }

    return _get(ApiEndpoints.clientCompletion(id));
  }

  /// `GET /client/stickers`: от 30 дней назад до 30 дней вперёд (F6).
  Future<DebugSample> stickers() => _get(
    ApiEndpoints.clientStickers,
    query: StickersRangeRequest(from: _today(-30), to: _today(30))
        .toQueryParameters(),
  );

  static DateTime _today(int shiftDays) =>
      CalendarDate.addDays(CalendarDate.dateOnly(DateTime.now()), shiftDays);

  Future<DebugSample> _forFirstTrainer(String Function(String id) path) async {
    final trainerId = _firstTrainerId((await trainers()).body);
    if (trainerId == null) {
      return const DebugSample(
        path: ApiEndpoints.clientTrainers,
        status: null,
        body: 'no trainers in GET /client/trainers',
      );
    }

    return _get(path(trainerId));
  }

  /// `ResponseType.plain` — тело приходит строкой без разбора, ровно как с
  /// сервера. `validateStatus` пропускает любой статус: ошибка API — тоже
  /// образец (например, 403 `client_not_linked`).
  Future<DebugSample> _get(String path, {Map<String, dynamic>? query}) async {
    final response = await _dio.get<String>(
      path,
      queryParameters: query,
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
      ),
    );

    return DebugSample(
      path: path,
      status: response.statusCode,
      body: _pretty(response.data ?? ''),
    );
  }

  static String? _firstTrainerId(String body) =>
      _firstString(body, 'items', 'trainer_id');

  /// Строка [key] первого элемента списка [list] в теле ответа.
  static String? _firstString(String body, String list, String key) {
    try {
      final json = jsonDecode(body);
      final items = json is Map ? json[list] : null;
      if (items is! List || items.isEmpty) return null;

      final first = items.first;
      final id = first is Map ? first[key] : null;
      return id is String && id.isNotEmpty ? id : null;
    } on FormatException {
      return null;
    }
  }

  static String _pretty(String body) {
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(body));
    } on FormatException {
      return body;
    }
  }
}
