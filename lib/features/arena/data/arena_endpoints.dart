/// Пути API Арены атлета (F1, BE-1.10…1.15).
///
/// TODO(arena): перенести в `ApiEndpoints` (`lib/core/config/api_endpoints.dart`)
/// при слиянии веток v1 — сейчас держим в фиче, чтобы не конфликтовать с
/// параллельными ветками (`docs/spec/decisions-arena.md`).
abstract final class ArenaEndpoints {
  /// `GET` (Bearer) — все Арены, где я участник: `{"items": [...]}`.
  static const clientLeaderboards = '/client/leaderboards';

  /// `GET` (Bearer) — рейтинг, открытый или закрытый.
  static String clientLeaderboard(String leaderboardId) =>
      '/client/leaderboards/$leaderboardId';

  /// `PUT` / `DELETE` (Bearer) — внести, исправить или удалить свой результат.
  static String clientLeaderboardResult(String leaderboardId) =>
      '/client/leaderboards/$leaderboardId/result';

  /// `PUT` / `DELETE` (Bearer) — 🔥 на чужой результат.
  static String clientResultReaction(String resultId) =>
      '/client/leaderboard-results/$resultId/reaction';

  /// `POST` (Bearer) — жалоба на строку рейтинга, `201`.
  static String clientResultReports(String resultId) =>
      '/client/leaderboard-results/$resultId/reports';
}
