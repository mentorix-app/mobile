abstract final class RouteNames {
  static const splash = '/splash';
  static const login = '/login';
  static const telegramOffer = '/onboarding/telegram';
  static const telegramCode = '/onboarding/telegram/code';
  static const invite = '/onboarding/invite';

  /// «Как вас зовут?»: первый шаг после входа, если имя пустое (все роли).
  static const onboardingName = '/onboarding/name';

  /// Вкладка «Тренировки» (список тренеров): корень первой ветки оболочки.
  static const home = '/';

  /// Вкладка «Профиль» клиента.
  static const profile = '/profile';

  /// Тема и язык внутри вкладки «Профиль».
  static const settings = '/profile/settings';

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

  /// Экраны клиента с тренировками: тренеры и статистика. Клиент попадает на них
  /// только после онбординга.
  static bool isWorkoutLocation(String location) =>
      location.startsWith('/trainers/') || location.startsWith('/progress');

  /// Профиль, настройки и привязка Telegram вне оболочки (тренер, администратор).
  static bool isAccountLocation(String location) =>
      location.startsWith('/account/');
}
