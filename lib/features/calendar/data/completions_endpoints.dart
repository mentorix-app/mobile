/// Пути BE-10.1 и BE-10.4.
///
/// TODO(today): перенести в `ApiEndpoints` после слияния веток v1 — сейчас
/// `lib/core/config/api_endpoints.dart` правят несколько веток параллельно
/// (docs/spec/decisions-today.md).
abstract final class CompletionsEndpoints {
  /// `GET` (Bearer) `?from=&to=` (RFC 3339, ≤ 93 дня) → `{"items": [...]}`.
  static const completions = '/client/completions';

  /// `GET` (Bearer) — одна отметка; чужая или недоступная — 404.
  static String completion(String completionId) =>
      '/client/completions/$completionId';
}
