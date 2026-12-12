/// Ключи локального хранилища — единственное место, где они записаны.
///
/// Строковых литералов ключей в остальном коде нет: опечатка в одном месте
/// иначе даёт «пустое» чтение без ошибки, а переименование требует поиска
/// по всему проекту.
abstract final class StorageKeys {
  // --- shared_preferences: не секреты, читаются часто ------------------------

  /// Выбранный режим темы: `system`, `light` или `dark`.
  static const themeMode = 'theme_mode';

  /// Язык приложения: `system`, `ru` или `en`. Нет значения — «Системный».
  static const localeMode = 'locale_mode';

  /// Флаг первой установки. Лежит в `shared_preferences`, потому что при
  /// удалении приложения он стирается, а Keychain на iOS — нет: нет флага —
  /// токены прошлой установки удаляются.
  static const secureStorageInstallFlag = 'secure_storage_install_flag';

  /// Предложение привязать Telegram закрыто для пользователя [userId].
  static String onboardingTelegramOfferDone(String userId) =>
      'onboarding_telegram_offer_done_$userId';

  /// Шаг приглашения пройден или отложен для пользователя [userId].
  static String onboardingInviteDone(String userId) =>
      'onboarding_invite_done_$userId';

  /// Запущенный таймер (JSON `TimerSession`): переживает убийство приложения.
  static const timerSession = 'timer_session';

  /// Отсчёт перед стартом таймера, выбранный в прошлый раз (0, 5, 10).
  static const timerCountdownSec = 'timer_countdown_sec';

  /// Звук таймера выключен.
  static const timerMuted = 'timer_muted';

  /// Последняя длина таймера отдыха.
  static const timerRestSec = 'timer_rest_sec';

  /// JSON `{leaderboard_id: {"rank": 5, "reactions": 3}}`: последнее увиденное
  /// место и 🔥 в Арене (D-22).
  static const arenaLastSeen = 'arena_last_seen_v1';

  /// JSON последнего ответа `GET /app/config` (F8): на случай, когда сети нет.
  static const appConfig = 'app_config_v1';

  /// Префикс кэша ответов для чтения без сети (MOB-7.3). Дальше — путь запроса
  /// с параметрами; при выходе стираются все ключи с этим префиксом.
  static const offlineCachePrefix = 'today_offline_cache:';

  /// JSON `ReminderSettings` — напоминание о тренировке.
  static const workoutReminder = 'reminders_workout_settings';

  /// JSON `{ключ категории: bool}` — категории уведомлений, до BE-3.2.
  static const notificationCategories = 'reminders_notification_categories';

  /// Есть ли тренер с программой (последнее, что видел «Сегодня»).
  static const remindersHasProgram = 'reminders_has_program';

  // --- flutter_secure_storage: секреты и персональные данные -----------------

  static const accessToken = 'access_token';
  static const refreshToken = 'refresh_token';
  static const expiresAt = 'expires_at';
  static const userId = 'user_id';

  /// Имя из Apple, которое ещё не принял бэкенд.
  static const pendingAppleName = 'pending_apple_name';

  /// Всё, что относится к сессии: очищается целиком при её окончании.
  static const sessionTokens = [accessToken, refreshToken, expiresAt, userId];
}
