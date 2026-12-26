abstract final class RouteNames {
  static const splash = '/splash';
  static const login = '/login';
  static const telegramOffer = '/onboarding/telegram';
  static const telegramCode = '/onboarding/telegram/code';
  static const invite = '/onboarding/invite';

  /// «Как вас зовут?»: первый шаг после входа, если имя пустое (все роли).
  static const onboardingName = '/onboarding/name';

  /// S-06 «Подключить Health»: последний шаг онбординга, можно пропустить.
  static const onboardingHealth = '/onboarding/health';

  /// Вкладка «Сегодня» (S-08): корень первой ветки оболочки и экран, куда
  /// клиент попадает после онбординга. Флаг `today` выключен — маршрут ведёт
  /// на [trainers].
  static const home = '/';

  /// Вкладка «Тренировки» (S-09): тренеры клиента.
  static const trainers = '/trainers';

  /// Вкладка «Арена» (S-15): табло рейтингов.
  static const arena = '/arena';

  /// Вкладка «Профиль» клиента.
  static const profile = '/profile';

  /// Тема и язык внутри вкладки «Профиль».
  static const settings = '/profile/settings';

  /// S-26 «Доступ тренеров к Health».
  static const profileSharing = '/profile/sharing';

  /// S-27 «Уведомления» (экран из ветки today).
  static const profileNotifications = '/profile/notifications';

  /// S-28 «Health»: подключение, статус, удаление данных.
  static const profileHealth = '/profile/health';

  /// Привязка Telegram из профиля: тот же экран ввода кода, что в онбординге
  /// ([telegramCode]), но успех возвращает в профиль, а не ведёт к приглашению.
  /// Открывается поверх оболочки, без панели: там клавиатура.
  static const profileTelegram = '/profile/telegram';

  /// Изменение имени из профиля — тот же экран, что [onboardingName]. Поверх
  /// оболочки, без панели: там клавиатура.
  static const profileName = '/profile/name';

  /// Профиль, настройки и привязка Telegram тренера и администратора: вне
  /// оболочки, без нижней панели (панель только у клиента).
  static const accountProfile = '/account/profile';
  static const accountSettings = '/account/settings';
  static const accountTelegram = '/account/telegram';
  static const accountName = '/account/name';

  /// Вкладка «Прогресс»: при одном тренере сразу его статистика, при нескольких —
  /// выбор тренера.
  static const progress = '/progress';

  /// Сегмент «Здоровье» (S-21) вкладки «Прогресс».
  static const progressTabParam = 'tab';
  static const progressHealthTab = 'health';
  static const progressHealth =
      '$progress?$progressTabParam=$progressHealthTab';

  /// Статистика и ответы тренера. Параметр — `trainer_id`.
  static const progressStats = '/progress/:trainerId';

  static String progressStatsPath(String trainerId) =>
      '/progress/${Uri.encodeComponent(trainerId)}';
  static const trainerWebOnly = '/trainer';
  static const adminWebOnly = '/admin';

  /// Программа клиента у тренера (экраны тренировок). Параметр — `trainer_id`.
  static const trainerProgram = '/trainers/:trainerId';

  static String trainerProgramPath(String trainerId) =>
      '/trainers/${Uri.encodeComponent(trainerId)}';

  /// День программы: параметры — `trainer_id` и `day_key` (стабильный ключ дня,
  /// не номер: номера меняются вместе с программой).
  static const workoutDay = '/trainers/:trainerId/days/:dayKey';

  static String workoutDayPath(String trainerId, String dayKey) =>
      '/trainers/${Uri.encodeComponent(trainerId)}/days/${Uri.encodeComponent(dayKey)}';

  /// Результат и отметка дня выполненным. Открывается поверх оболочки (без
  /// нижней панели) и получает `ProgramCubit` дня через `extra`.
  static const completeDay = '/trainers/:trainerId/days/:dayKey/complete';

  static String completeDayPath(String trainerId, String dayKey) =>
      '${workoutDayPath(trainerId, dayKey)}/complete';

  /// Таймер блока (S-13): поверх оболочки, без панели. Блок дня приходит в
  /// `extra` (`DayBlockRef`); без него маршрут ведёт на экран дня.
  static const workoutTimer = '/trainers/:trainerId/days/:dayKey/timer';

  static String workoutTimerPath(String trainerId, String dayKey) =>
      '${workoutDayPath(trainerId, dayKey)}/timer';

  /// Рейтинг комплекса (S-16) внутри вкладки «Арена». Параметр — `leaderboard_id`.
  static const arenaLeaderboard = '/arena/:leaderboardId';

  static String arenaLeaderboardPath(String leaderboardId) =>
      '/arena/${Uri.encodeComponent(leaderboardId)}';

  /// Раскрытие места (S-18): поверх оболочки, `ArenaRevealArgs` в `extra`;
  /// без него маршрут ведёт в рейтинг.
  static const arenaReveal = '/arena/:leaderboardId/reveal';

  static String arenaRevealPath(String leaderboardId) =>
      '${arenaLeaderboardPath(leaderboardId)}/reveal';

  /// Экраны клиента с тренировками: тренеры, Арена и статистика. Клиент
  /// попадает на них только после онбординга.
  static bool isWorkoutLocation(String location) =>
      location == trainers ||
      location.startsWith('$trainers/') ||
      location == arena ||
      location.startsWith('$arena/') ||
      location.startsWith('/progress');

  /// Профиль, настройки и привязка Telegram вне оболочки (тренер, администратор).
  static bool isAccountLocation(String location) =>
      location.startsWith('/account/');
}
