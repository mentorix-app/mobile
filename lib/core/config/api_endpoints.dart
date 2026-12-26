/// Пути API относительно `ApiConfig.baseUrl`. Литералы вида `'/auth/...'`
/// в остальном коде не пишутся — только отсюда.
///
/// Контракт: `docs/auth_api.md`.
abstract final class ApiEndpoints {
  // --- авторизация -----------------------------------------------------------

  /// `POST` — вход через Google. Публичный.
  static const authGoogle = '/auth/google';

  /// `POST` — вход через Apple. Публичный.
  static const authApple = '/auth/apple';

  /// `POST` — обновление токенов. Публичный, refresh-токен одноразовый.
  static const authRefresh = '/auth/refresh';

  /// `POST` — завершение сессии по refresh-токену. Публичный.
  static const authLogout = '/auth/logout';

  /// `POST` (Bearer) — завершение всех сессий пользователя.
  static const authLogoutAll = '/auth/logout-all';

  /// `GET` / `PATCH` (Bearer) — профиль.
  static const authMe = '/auth/me';

  /// `POST` (Bearer) — привязка Telegram по коду от бота.
  static const authTelegramLink = '/auth/telegram/link';

  // --- конфигурация приложения (F8) -----------------------------------------

  /// `GET` — минимальная версия и флаги. Публичный, без токена.
  static const appConfig = '/app/config';

  // --- клиент ----------------------------------------------------------------

  /// `POST` (Bearer) — принять приглашение тренера (токен, `inv_…` или ссылка).
  static const clientInviteAccept = '/client/invites/accept';

  /// `GET` (Bearer) — тренеры клиента: `{"items": [...]}`, пустой массив —
  /// тренера нет. Вызывается после `GET /auth/me`.
  static const clientAvatar = '/client/avatar';

  static const clientTrainers = '/client/trainers';

  /// `PATCH` — доступ тренера к Health.
  static String clientTrainerSharing(String trainerId) =>
      '/client/trainers/$trainerId/sharing';

  /// `GET` (Bearer) — программа клиента у тренера: назначение, недели, дни,
  /// блоки, `completed_days`. Контракт: `docs/backend_client_api.md`.
  static String clientTrainerProgram(String trainerId) =>
      '/client/trainers/$trainerId/program';

  /// `POST` (Bearer) — отметить день выполненным: `{program_assignment_id,
  /// program_version_id, completion_cycle_id, day_key, result_text}`. Ответ 201.
  static String clientTrainerCompletions(String trainerId) =>
      '/client/trainers/$trainerId/completions';

  /// `GET` (Bearer) — статистика клиента у тренера: прогресс, активность и до 30
  /// последних отметок с ответами тренера. Подписанную ссылку бота
  /// (`/client/analytics`) приложение не использует.
  static String clientTrainerAnalytics(String trainerId) =>
      '/client/trainers/$trainerId/analytics';

  /// `GET` (Bearer) `?from=&to=` (RFC 3339, ≤ 93 дня) — отметки за период
  /// для календаря: `{"items": [...]}` (BE-10.1).
  static const clientCompletions = '/client/completions';

  /// `GET` (Bearer) — одна отметка; чужая или недоступная — 404 (BE-10.4).
  static String clientCompletion(String completionId) =>
      '/client/completions/$completionId';

  /// `GET` (Bearer) `?from=YYYY-MM-DD&to=YYYY-MM-DD` — стикеры за период:
  /// `{"items": [...]}` (BE-6.2).
  static const clientStickers = '/client/stickers';

  /// `PUT` `{icon, color, text}` → 200 стикер; `DELETE` → 204 (BE-6.3, 6.4).
  /// [dayKey] — дата `YYYY-MM-DD`.
  static String clientSticker(String dayKey) => '/client/stickers/$dayKey';

  /// `GET` / `PUT` — категории уведомлений (BE-3.2); `PUT` заменяет все поля.
  static const clientNotificationSettings = '/client/notification-settings';

  /// Дни Health: `GET ?from=&to=`, `PUT` пакета до 31 дня, `DELETE` — всё.
  static const clientHealthDaily = '/client/health/daily';

  /// `PUT` → 204 — зарегистрировать iPhone для push, `DELETE` → 204 — убрать.
  static String clientPushDevice(String installationId) =>
      '/client/push-devices/$installationId';

  // --- Арена (F1, BE-1.10…1.15) ---------------------------------------------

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

  /// `POST` — возврат из веб-потока Apple на Android (Return URL Services ID).
  /// Сессию не создаёт: приложение после возврата само шлёт `id_token`.
  static const authAppleCallback = '/auth/apple/callback';
}
