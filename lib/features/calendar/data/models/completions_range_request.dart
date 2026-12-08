/// Запрос отметок за период (BE-10.1, `GET /client/completions`): границы —
/// RFC 3339 в UTC, период не длиннее 93 дней (проверяет бэкенд).
class CompletionsRangeRequest {
  const CompletionsRangeRequest({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  Map<String, dynamic> toQueryParameters() => {
    'from': from.toUtc().toIso8601String(),
    'to': to.toUtc().toIso8601String(),
  };
}
