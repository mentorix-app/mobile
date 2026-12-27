// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Mentorix';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsOpenAction => 'Настройки';

  @override
  String get navWorkouts => 'Тренировки';

  @override
  String get navProgress => 'Прогресс';

  @override
  String get navProfile => 'Профиль';

  @override
  String get settingsSectionAppearance => 'Оформление';

  @override
  String get settingsSectionLanguage => 'Язык';

  @override
  String get settingsSectionAbout => 'О приложении';

  @override
  String get settingsAboutVersion => 'Версия';

  @override
  String get settingsAboutPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsAboutTerms => 'Условия использования';

  @override
  String get settingsLinkOpenFailed => 'Не удалось открыть ссылку';

  @override
  String get settingsThemeLabel => 'Тема';

  @override
  String get themeOptionSystem => 'Системная';

  @override
  String get themeOptionLight => 'Светлая';

  @override
  String get themeOptionDark => 'Тёмная';

  @override
  String get retryAction => 'Повторить';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Войдите, чтобы продолжить';

  @override
  String get signInWithGoogle => 'Продолжить с Google';

  @override
  String get signInWithApple => 'Продолжить с Apple';

  @override
  String get loginTelegramHint =>
      'Занимались через Telegram? Войдите через Google или Apple, а Telegram привяжете на следующем шаге.';

  @override
  String get telegramOfferTitle => 'Вы уже занимаетесь через Telegram?';

  @override
  String get telegramOfferBody =>
      'Привяжите его, чтобы продолжить со старой учётной записью и данными.';

  @override
  String get telegramLinkAction => 'Привязать Telegram';

  @override
  String get telegramSkipAction => 'Нет, пропустить';

  @override
  String get telegramCodeTitle => 'Введите код';

  @override
  String get telegramCodeHint => '8 символов от бота';

  @override
  String get telegramStep1 => 'Откройте бота и нажмите «Старт».';

  @override
  String get telegramStep2 => 'Бот пришлёт код, он действует 10 минут.';

  @override
  String get telegramStep3 => 'Вернитесь сюда и введите код.';

  @override
  String get telegramOpenBotAction => 'Открыть бота';

  @override
  String get telegramCodeSpentHint =>
      'Код уже использован или истёк. Получите новый в боте.';

  @override
  String get inviteTitle => 'Приглашение тренера';

  @override
  String get inviteBody =>
      'Вставьте ссылку или код приглашения, который прислал тренер.';

  @override
  String get inviteHint => 'Ссылка или код';

  @override
  String get inviteAcceptAction => 'Принять приглашение';

  @override
  String get inviteSkipAction => 'Позже';

  @override
  String inviteAccepted(String trainer) {
    return 'Вы привязаны к тренеру: $trainer';
  }

  @override
  String get inviteAcceptedNoName => 'Приглашение принято';

  @override
  String get trainersTitle => 'Мои тренеры';

  @override
  String get trainerDefaultName => 'Тренер';

  @override
  String get trainersEmptyTitle => 'У вас пока нет тренера';

  @override
  String get trainersEmptyBody =>
      'Введите ссылку или код приглашения от тренера, чтобы увидеть программу.';

  @override
  String get trainersEmptyAction => 'Ввести приглашение';

  @override
  String get logoutAction => 'Выйти';

  @override
  String get logoutDialogTitle => 'Выйти из аккаунта?';

  @override
  String get logoutDialogBody =>
      'Программы и результаты сохранятся. Чтобы вернуться, войдите тем же способом.';

  @override
  String get cancelAction => 'Отмена';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileOpenAction => 'Профиль';

  @override
  String get profileNameLabel => 'Имя';

  @override
  String get nameTitle => 'Как вас зовут?';

  @override
  String get nameHint => 'Ваше имя';

  @override
  String get nameSaveAction => 'Сохранить';

  @override
  String get profileNameEditAction => 'Изменить имя';

  @override
  String get profileEmailLabel => 'Почта';

  @override
  String get profileLanguageLabel => 'Язык';

  @override
  String get languageSystem => 'Системный';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileValueEmpty => 'Не указано';

  @override
  String get deleteAccountAction => 'Удалить аккаунт';

  @override
  String get deleteAccountDialogTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountDialogBody =>
      'Будет удалено всё: связь с тренером, программы, отметки тренировок и комментарии тренера, привязка Telegram. Восстановить аккаунт и данные будет нельзя.';

  @override
  String get deleteAccountConfirmAction => 'Удалить навсегда';

  @override
  String get errorNetwork =>
      'Нет соединения или сервер просыпается. Проверьте связь и повторите.';

  @override
  String get errorServerUnavailable =>
      'Сервис временно недоступен. Попробуйте позже.';

  @override
  String get errorTooManyRequests =>
      'Слишком много попыток. Подождите немного и повторите.';

  @override
  String get errorSessionExpired => 'Сессия закончилась. Войдите снова.';

  @override
  String get errorSocialRejected => 'Вход не удался. Попробуйте ещё раз.';

  @override
  String get errorSocialUnavailable => 'Этот способ входа сейчас недоступен.';

  @override
  String get errorGoogleNotConfigured =>
      'Google sign-in не настроен: запусти с --dart-define-from-file=config/stage.json';

  @override
  String get errorAppleNotConfigured =>
      'Apple sign-in не настроен: запусти с --dart-define-from-file=config/stage.json';

  @override
  String get errorAppleStateMismatch =>
      'Не удалось проверить ответ Apple. Попробуйте войти ещё раз.';

  @override
  String get errorAppleConfirmationRetry =>
      'Не удалось подтвердить вход через Apple. Повторите: окно Apple откроется снова.';

  @override
  String get errorAppleAccountMismatch =>
      'Вы вошли другим Apple ID, не тем, которым создан аккаунт. Выберите тот же Apple ID.';

  @override
  String get errorAccountDeletionUnavailable =>
      'Этот аккаунт нельзя удалить из приложения. Обратитесь в поддержку.';

  @override
  String get errorAccountDeletionFailed =>
      'Не удалось удалить аккаунт. Попробуйте позже.';

  @override
  String get errorInvalidRequest =>
      'Не удалось обработать запрос. Проверьте введённые данные.';

  @override
  String get errorTelegramCodeInvalid =>
      'Код неверный, просрочен или уже использован.';

  @override
  String get errorAccountNotFound => 'Учётной записи больше нет.';

  @override
  String get errorTelegramConflict =>
      'Этот Telegram уже связан с другой учётной записью, объединить их нельзя.';

  @override
  String get errorTelegramAlreadyLinked =>
      'К вашей учётной записи уже привязан другой Telegram.';

  @override
  String get errorInviteNotFound =>
      'Приглашение не найдено. Проверьте ссылку или код.';

  @override
  String get errorInviteExpired =>
      'Срок приглашения истёк. Попросите у тренера новое.';

  @override
  String get errorInviteConsumed =>
      'Это приглашение уже использовал другой человек.';

  @override
  String get errorInviteClientLimit => 'У тренера сейчас нет свободных мест.';

  @override
  String get errorInviteNotAllowed =>
      'С вашей учётной записью это приглашение принять нельзя.';

  @override
  String get errorAdminAccount =>
      'Учётная запись администратора не может принимать приглашения.';

  @override
  String get errorWorkoutNotLinked => 'Вы больше не связаны с этим тренером.';

  @override
  String get errorWorkoutBlocked => 'Тренер ограничил вам доступ к программе.';

  @override
  String get errorWorkoutDayNotFound => 'Этого дня больше нет в программе.';

  @override
  String get errorWorkoutAlreadyCompleted => 'Этот день уже отмечен.';

  @override
  String get errorWorkoutProgramChanged =>
      'Тренер обновил программу. Проверьте день и отправьте результат снова.';

  @override
  String get errorWorkoutInvalidResult =>
      'Результат не принят. Он не должен быть пустым или длиннее 1000 символов.';

  @override
  String get errorUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errorOpenTelegram => 'Не удалось открыть Telegram.';

  @override
  String get trainerWebOnlyTitle =>
      'Тренерские инструменты пока в веб-кабинете';

  @override
  String get trainerOpenDashboardAction => 'Открыть дашборд';

  @override
  String get adminWebOnlyTitle =>
      'Администрирование доступно только в веб-кабинете';

  @override
  String get errorOpenDashboard => 'Не удалось открыть браузер.';

  @override
  String get programTitle => 'Программа';

  @override
  String get programNotAssignedTitle => 'Программа не назначена';

  @override
  String get programNotAssignedBody =>
      'Тренер ещё не назначил вам программу. Потяните вниз, чтобы обновить.';

  @override
  String weekLabel(int number) {
    return 'Неделя $number';
  }

  @override
  String dayLabel(int number) {
    return 'День $number';
  }

  @override
  String get dayRest => 'День отдыха';

  @override
  String get dayCompleted => 'Выполнено';

  @override
  String programProgress(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String get programFinished =>
      'Программа пройдена, тренер назначит следующую.';

  @override
  String programDayExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '$_temp0';
  }

  @override
  String get blockTypeSingle => 'Одиночный';

  @override
  String get blockTypeEmom => 'EMOM';

  @override
  String get blockTypeAmrap => 'AMRAP';

  @override
  String get blockTypeForTime => 'На время';

  @override
  String get blockTypeIntervals => 'Интервалы';

  @override
  String get blockTypeChipper => 'Чиппер';

  @override
  String get blockTypeSuperset => 'Суперсет';

  @override
  String get blockTypeSkillWork => 'Работа над навыком';

  @override
  String get blockTypeStrength => 'Силовая часть';

  @override
  String get blockTypeConditioning => 'Кондиционная часть';

  @override
  String get blockTypeGymnastics => 'Гимнастика';

  @override
  String get blockTypeWeightlifting => 'Тяжёлая атлетика';

  @override
  String get blockTypeUnknown => 'Блок';

  @override
  String workoutDayTitle(int week, int day) {
    return 'Неделя $week, день $day';
  }

  @override
  String get dayRestBody => 'В этот день тренировки нет.';

  @override
  String get exerciseDefaultName => 'Упражнение';

  @override
  String exerciseSetsLabel(String value) {
    return 'Подходы: $value';
  }

  @override
  String exerciseRepsLabel(String value) {
    return 'Повторы: $value';
  }

  @override
  String exerciseRoundsLabel(String value) {
    return 'Раунды / минуты: $value';
  }

  @override
  String exerciseSetsRepsSemantics(String sets, String reps) {
    return 'Подходы $sets, повторы $reps';
  }

  @override
  String blockRoundsParam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раунда',
      many: '$count раундов',
      few: '$count раунда',
      one: '$count раунд',
    );
    return '$_temp0';
  }

  @override
  String blockTimeMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String blockTimeMinSec(int minutes, int seconds) {
    return '$minutes мин $seconds сек';
  }

  @override
  String blockTimeSeconds(int seconds) {
    return '$seconds сек';
  }

  @override
  String blockTimeCapParam(String time) {
    return 'лимит $time';
  }

  @override
  String blockWorkParam(String time) {
    return 'работа $time';
  }

  @override
  String blockRestParam(String time) {
    return 'отдых $time';
  }

  @override
  String get showMoreAction => 'Показать полностью';

  @override
  String get showLessAction => 'Свернуть';

  @override
  String programContinueAction(int week, int day) {
    return 'Продолжить: неделя $week, день $day';
  }

  @override
  String get profileTelegramLabel => 'Telegram';

  @override
  String get profileTelegramLinked => 'Привязан';

  @override
  String get profileTelegramNotLinked => 'Не привязан';

  @override
  String get profileTelegramLinkAction => 'Привязать';

  @override
  String get dayCompleteAction => 'Отметить выполненной';

  @override
  String get completeTitle => 'Результат тренировки';

  @override
  String get completeHint =>
      'Как прошла тренировка? Напишите, что сделали, с каким весом и как себя чувствовали.';

  @override
  String get completeFieldHint =>
      'Например: 5×5 по 80 кг, последний подход тяжело';

  @override
  String completeCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get completeNextAction => 'Далее';

  @override
  String get completeConfirmTitle => 'Отметить выполненной?';

  @override
  String get completeConfirmBody =>
      'Отменить отметку и изменить результат будет нельзя. Тренер увидит:';

  @override
  String get completeConfirmAction => 'Отметить';

  @override
  String get completeBackAction => 'Назад';

  @override
  String get completeSavedMessage => 'Тренировка отмечена';

  @override
  String get completeSavedRefreshFailed =>
      'Отмечено, но обновить программу не удалось. Потяните вниз, чтобы обновить.';

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsOpenAction => 'Результаты тренировок';

  @override
  String get statsCurrentProgram => 'Текущая программа';

  @override
  String get statsActivity => 'Активность';

  @override
  String get statsResults => 'Результаты тренировок';

  @override
  String get statsTrainerReply => 'Ответ тренера';

  @override
  String get statsTotal => 'Всего';

  @override
  String get statsLast7Days => 'За 7 дней';

  @override
  String get statsLast30Days => 'За 30 дней';

  @override
  String get statsWeekStreak => 'Серия недель';

  @override
  String get statsEmptyResults => 'Вы ещё не отмечали тренировки';

  @override
  String statsWeekProgress(int week, int done, int total) {
    return 'Неделя $week: $done из $total';
  }

  @override
  String get navToday => 'Сегодня';

  @override
  String get navArena => 'Арена';

  @override
  String get shellComingSoon => 'Скоро';

  @override
  String get shellUpdateTitle => 'Обновите приложение';

  @override
  String get shellUpdateBody =>
      'Эта версия Mentorix больше не поддерживается. Обновите приложение, чтобы продолжить тренировки — данные сохранятся.';

  @override
  String get shellUpdateOpenAppStore => 'Открыть App Store';

  @override
  String get shellUpdateOpenGooglePlay => 'Открыть Google Play';

  @override
  String get trainersNoProgram => 'Тренер ещё не назначил программу';

  @override
  String get trainersProgressLabel => 'Прогресс';

  @override
  String trainersProgressValue(int done, int total) {
    return '$done из $total';
  }

  @override
  String get trainersNextLabel => 'Далее';

  @override
  String trainersNextDay(int week, int day) {
    return 'Неделя $week · День $day';
  }

  @override
  String get trainersArenaChip => '🏆 Арена';

  @override
  String trainersLastWorkout(String when) {
    return 'Последняя тренировка: $when';
  }

  @override
  String get trainersLastWorkoutToday => 'сегодня';

  @override
  String get trainersLastWorkoutYesterday => 'вчера';

  @override
  String trainersLastWorkoutDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get trainersAddByCode => 'Добавить тренера по коду';

  @override
  String get profileAvatarVisibility =>
      'Имя и фото видят тренеры и атлеты ваших программ';

  @override
  String get profileAvatarEdit => 'Изменить фото профиля';

  @override
  String get profileAvatarGallery => 'Выбрать из галереи';

  @override
  String get profileAvatarCamera => 'Сделать фото';

  @override
  String get profileAvatarRemove => 'Удалить фото';

  @override
  String get profileAvatarCrop => 'Обрезать фото';

  @override
  String get errorAvatarTooLarge =>
      'Фото слишком большое. Выберите изображение меньшего размера.';

  @override
  String get errorAvatarUnsupported =>
      'Формат фото не поддерживается. Выберите JPEG или PNG.';

  @override
  String get errorAvatarInvalid =>
      'Не удалось обработать фото. Выберите другое изображение.';

  @override
  String get errorAvatarSelection =>
      'Не удалось открыть камеру или галерею. Проверьте разрешения приложения.';

  @override
  String get healthSharingTitle => 'Доступ к Health';

  @override
  String get healthSharingHint =>
      'По умолчанию выключено. Тренер увидит шаги, калории, пульс, сон и вес по дням, только если вы включите доступ. Выключите — сразу перестанет.';

  @override
  String get errorSharingBlocked =>
      'Тренер ограничил доступ. Изменить доступ к Health нельзя.';

  @override
  String get profileHealthSharing => 'Доступ тренеров к Health';

  @override
  String get profileNotifications => 'Уведомления';

  @override
  String get profileHealthApple => 'Apple Health';

  @override
  String get profileHealthConnect => 'Health Connect';

  @override
  String get timerTitle => 'Таймер';

  @override
  String get timerModeForTime => 'For Time';

  @override
  String get timerModeAmrap => 'AMRAP';

  @override
  String get timerModeEmom => 'EMOM';

  @override
  String get timerModeIntervals => 'Интервалы';

  @override
  String get timerModeStopwatch => 'Секундомер';

  @override
  String get timerModeRest => 'Таймер отдыха';

  @override
  String timerCapParam(String time) {
    return 'кэп $time';
  }

  @override
  String timerRoundsParam(int count) {
    return 'раундов: $count';
  }

  @override
  String timerIntervalsParam(String work, String rest) {
    return '$work работа / $rest отдых';
  }

  @override
  String get timerPhaseGetReady => 'ПРИГОТОВЬТЕСЬ';

  @override
  String get timerPhaseElapsed => 'ПРОШЛО';

  @override
  String get timerPhaseRemaining => 'ОСТАЛОСЬ';

  @override
  String get timerPhaseWork => 'РАБОТА';

  @override
  String get timerPhaseRest => 'ОТДЫХ';

  @override
  String get timerPhaseDone => 'ГОТОВО';

  @override
  String get timerPhaseCapped => 'КЭП';

  @override
  String timerUntilCap(String time) {
    return '$time до кэпа';
  }

  @override
  String timerRoundOf(int round, int total) {
    return 'Раунд $round из $total';
  }

  @override
  String timerRoundOpen(int round) {
    return 'Раунд $round';
  }

  @override
  String get timerRoundChip => 'Раунд';

  @override
  String get timerRoundsChip => 'Раунды';

  @override
  String get timerTapNextRound => 'тап — следующий';

  @override
  String get timerTapAddRound => 'тап — +1 раунд';

  @override
  String get timerRoundCounterHint =>
      'Тап — следующий раунд, удерживать — отменить';

  @override
  String get timerCountdownLabel => 'Отсчёт перед стартом';

  @override
  String timerSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String get timerRestLabel => 'Длина отдыха';

  @override
  String get timerRestCustom => 'Свой';

  @override
  String get timerRestLess => 'Короче отдых';

  @override
  String get timerRestMore => 'Длиннее отдых';

  @override
  String get timerStart => 'Старт';

  @override
  String get timerPause => 'Пауза';

  @override
  String get timerResume => 'Продолжить';

  @override
  String get timerFinish => 'Финиш';

  @override
  String get timerFinishHint => 'Записать время';

  @override
  String get timerKeepAwakeNote =>
      'Экран не гаснет · звук и вибрация на смене интервала';

  @override
  String get timerSoundOn => 'Звук включён';

  @override
  String get timerSoundOff => 'Звук выключен';

  @override
  String get timerClose => 'Закрыть';

  @override
  String get timerInstructionTitle => 'ИНСТРУКЦИЯ ТРЕНЕРА';

  @override
  String get timerExitTitle => 'Остановить таймер?';

  @override
  String get timerExitBody => 'Время не сохранится.';

  @override
  String get timerExitConfirm => 'Остановить';

  @override
  String get timerExitCancel => 'Продолжить';

  @override
  String get timerResultTitle => 'Итог';

  @override
  String get timerResultCapped => 'CAP — кэп истёк';

  @override
  String timerResultRounds(int count) {
    return 'Раундов: $count';
  }

  @override
  String get timerResultSave => 'Записать результат';

  @override
  String get timerResultDone => 'Готово';

  @override
  String get timerAgain => 'Ещё раз';

  @override
  String get timerNotifStart => 'Старт!';

  @override
  String timerNotifWork(int round) {
    return 'Работа — раунд $round';
  }

  @override
  String timerNotifMinute(int round) {
    return 'Минута $round';
  }

  @override
  String get timerNotifRest => 'Отдых';

  @override
  String get timerNotifEnd => 'Время вышло';

  @override
  String get programBlockTypeNote => 'Заметка тренера';

  @override
  String programMapWeekShort(int number) {
    return 'Н$number';
  }

  @override
  String programMapDayShort(int number) {
    return 'Д$number';
  }

  @override
  String get programMapNext => 'далее';

  @override
  String programMapMoreWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ещё $count недели',
      many: 'ещё $count недель',
      few: 'ещё $count недели',
      one: 'ещё $count неделя',
    );
    return '$_temp0';
  }

  @override
  String get programMapShowLess => 'Свернуть';

  @override
  String get programMapLegendDone => 'выполнено, дата';

  @override
  String get programMapLegendRest => 'отдых';

  @override
  String get programMapLegendNext => 'далее';

  @override
  String get programMapLegendArena => 'Арена';

  @override
  String get programMapLegendNote => 'заметка';

  @override
  String programMapCellLabel(int week, int day) {
    return 'Неделя $week, день $day';
  }

  @override
  String programMapCellDone(String date) {
    return 'выполнено $date';
  }

  @override
  String get programMapCellDoneNoDate => 'выполнено';

  @override
  String get programMapCellRest => 'отдых';

  @override
  String get programMapCellNext => 'следующая тренировка';

  @override
  String get programMapCellArena => 'комплекс Арены';

  @override
  String get programMapCellNote => 'заметка тренера';

  @override
  String programMapSelectWeek(int number) {
    return 'Показать неделю $number';
  }

  @override
  String programDayRowDone(String date) {
    return 'Выполнено $date';
  }

  @override
  String get programDayRowDoneNoDate => 'Выполнено';

  @override
  String get programDayRowNext => 'Далее';

  @override
  String programDayBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блока',
      many: '$count блоков',
      few: '$count блока',
      one: '$count блок',
    );
    return '$_temp0';
  }

  @override
  String programDayRestTitle(int number) {
    return 'День $number · отдых';
  }

  @override
  String get programDayRestNote => '📝 заметка тренера';

  @override
  String get dayRestBannerBody => 'Отмечать не нужно, в прогресс не входит';

  @override
  String get dayNextWorkoutTitle => 'Следующая тренировка';

  @override
  String get dayNextWorkoutOpen => 'Открыть';

  @override
  String dayTrainerNoteCaption(String name) {
    return '$name · заметка тренера';
  }

  @override
  String get dayArenaChip => '🏆 Арена';

  @override
  String get dayTimerAction => 'Таймер';

  @override
  String get dayArenaSubmitAction => 'Внести результат';

  @override
  String get dayArenaEditAction => 'Изменить';

  @override
  String dayArenaMyPlace(int rank, int total) {
    return 'Ваше место #$rank из $total';
  }

  @override
  String navTabHasNews(String tab) {
    return '$tab, есть новое';
  }

  @override
  String dayArenaSubmittedCount(int submitted, int total) {
    return '$submitted из $total закрыли';
  }

  @override
  String dayCompletedAt(String date) {
    return 'Выполнено · $date';
  }

  @override
  String get dayAwaitingTrainer => 'Тренер ещё не ответил — придёт уведомление';

  @override
  String get exerciseTechnique => 'Техника';

  @override
  String get exerciseTrainerInstruction => 'Инструкция тренера';

  @override
  String get exerciseOpenYoutube => 'Открыть в YouTube';

  @override
  String get exerciseOpenVideo => 'Открыть видео';

  @override
  String get exerciseVideoOpenFailed => 'Не удалось открыть видео';

  @override
  String exerciseWatchVideo(String name) {
    return 'Смотреть видео: $name';
  }

  @override
  String exerciseOpenDetails(String name) {
    return 'Подробнее об упражнении: $name';
  }

  @override
  String get arenaTitle => 'Арена';

  @override
  String get arenaSubtitle => 'Результаты комплексов из ваших программ';

  @override
  String get arenaFilterAll => 'Все';

  @override
  String get arenaNoTrainerTitle => 'Нет тренера';

  @override
  String get arenaNoTrainerBody =>
      'Арена появится, когда тренер назначит вам программу.';

  @override
  String get arenaNoBoardsTitle =>
      'В ваших программах пока нет комплексов Арены';

  @override
  String get arenaNoBoardsBody =>
      'Когда тренер включит Арену на комплексе, рейтинг появится здесь.';

  @override
  String arenaWeekDayShort(int week, int day) {
    return 'Н$week Д$day';
  }

  @override
  String get arenaScoreTypeTime => 'время';

  @override
  String get arenaScoreTypeRoundsReps => 'раунды';

  @override
  String get arenaScoreTypeReps => 'повторы';

  @override
  String get arenaScoreTypeLoadKg => 'кг';

  @override
  String get arenaScoreTypeDistanceM => 'метры';

  @override
  String get arenaScoreTypeCalories => 'ккал';

  @override
  String arenaRankOf(int rank, int total) {
    return '#$rank из $total';
  }

  @override
  String arenaSubmittedOf(int submitted, int total) {
    return '$submitted из $total';
  }

  @override
  String arenaDeltaDown(int count) {
    return '↓$count обогнали';
  }

  @override
  String arenaDeltaUp(int count) {
    return '↑$count';
  }

  @override
  String arenaReactionsNew(int count) {
    return '+$count 🔥';
  }

  @override
  String get arenaLockedHint => 'Откроется после вашего результата';

  @override
  String arenaOpenDay(int week, int day) {
    return 'Открыть Неделю $week · День $day';
  }

  @override
  String get arenaHiddenStatus => 'Снят тренером';

  @override
  String arenaLockedDone(int submitted, int total) {
    return '$submitted из $total уже закрыли';
  }

  @override
  String get arenaLockedBody =>
      'Рейтинг откроется, когда вы внесёте свой результат в тренировке';

  @override
  String get arenaEmptyTitle => 'Пока никто не закрыл';

  @override
  String arenaEmptyBody(int week, int day) {
    return 'Комплекс в тренировке Неделя $week · День $day. Первый результат задаст планку остальным';
  }

  @override
  String arenaEmptyParticipants(int count, int submitted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0 · пока $submitted закрыли';
  }

  @override
  String get arenaHiddenTitle => 'Ваш результат снят тренером';

  @override
  String arenaHiddenReason(String reason) {
    return 'Причина: «$reason».';
  }

  @override
  String get arenaHiddenBody =>
      'Исправить результат можно в тренировке — тренер увидит правку и решит, вернуть ли его.';

  @override
  String get arenaHiddenFootnote =>
      'Вашего результата нет в рейтинге, но сам рейтинг вам доступен';

  @override
  String arenaNotSubmitted(int count) {
    return 'Ещё не закрыли: $count';
  }

  @override
  String get arenaRowHint => 'Тап по чужой строке — 🔥 или пожаловаться';

  @override
  String get arenaYou => 'Вы';

  @override
  String get arenaNotFoundTitle => 'Тренер выключил этот комплекс';

  @override
  String get arenaOpenWorkout => 'Открыть тренировку';

  @override
  String get arenaMoreActions => 'Ещё';

  @override
  String get arenaReactAction => 'Поставить 🔥';

  @override
  String get arenaUnreactAction => 'Убрать 🔥';

  @override
  String get arenaReportAction => 'Пожаловаться';

  @override
  String get arenaReportTitle => 'Что не так?';

  @override
  String get arenaReportReasonName => 'Неприемлемое имя';

  @override
  String get arenaReportReasonAvatar => 'Неприемлемое фото';

  @override
  String get arenaReportReasonFake => 'Ненастоящий результат';

  @override
  String get arenaReportReasonOther => 'Другое';

  @override
  String get arenaReportSent => 'Жалоба отправлена. Тренер разберётся';

  @override
  String arenaScoreCapped(String reps) {
    return 'CAP $reps';
  }

  @override
  String arenaUnitKg(String value) {
    return '$value кг';
  }

  @override
  String arenaUnitMeters(String value) {
    return '$value м';
  }

  @override
  String arenaUnitKcal(String value) {
    return '$value ккал';
  }

  @override
  String get arenaResultTitle => 'Ваш результат';

  @override
  String arenaCapLabel(String time) {
    return 'кэп $time';
  }

  @override
  String get arenaTimeFinished => 'Уложился';

  @override
  String get arenaTimeCapped => 'Не уложился в кэп';

  @override
  String arenaCappedQuestion(String time) {
    return 'Сколько повторений успел за $time?';
  }

  @override
  String get arenaCappedHint =>
      'Такие результаты идут ниже всех, кто уложился, а между собой — по числу повторений';

  @override
  String get arenaFromTimer => '⏱ из таймера';

  @override
  String get arenaMinutesLabel => 'мин';

  @override
  String get arenaSecondsLabel => 'сек';

  @override
  String get arenaRoundsLabel => 'Полных раундов';

  @override
  String get arenaRoundRepsLabel => 'Повторений в неполном раунде';

  @override
  String arenaTotal(String value) {
    return 'Итог: $value';
  }

  @override
  String get arenaRepsLabel => 'Повторений';

  @override
  String get arenaLoadLabel => 'Вес, кг';

  @override
  String get arenaDistanceLabel => 'Дистанция, м';

  @override
  String get arenaCaloriesLabel => 'Калории, ккал';

  @override
  String get arenaDecrease => 'Уменьшить';

  @override
  String get arenaIncrease => 'Увеличить';

  @override
  String get arenaNoteHint => 'Заметка: видят только вы и тренер';

  @override
  String get arenaVisibilityHint =>
      'Результат увидят атлеты программы и тренер';

  @override
  String get arenaSubmitAction => 'Отправить результат';

  @override
  String get arenaDeleteAction => 'Удалить результат';

  @override
  String get arenaDeleteConfirmTitle => 'Удалить результат?';

  @override
  String get arenaDeleteConfirmBody => 'Рейтинг снова закроется.';

  @override
  String get arenaDeleted => 'Результат удалён';

  @override
  String get arenaErrorMissing => 'Введи результат';

  @override
  String get arenaErrorTimeRange => 'Введи время от 0:01 до 24:00:00';

  @override
  String arenaErrorTimeOverCap(String time) {
    return 'Время не может быть больше кэпа $time';
  }

  @override
  String get arenaErrorCapNotAllowed => 'У этого комплекса нет кэпа';

  @override
  String get arenaErrorCappedReps => 'Введи повторы от 0 до 100 000';

  @override
  String get arenaErrorRounds => 'Раунды: от 0 до 1000';

  @override
  String get arenaErrorRoundReps => 'Повторы: от 0 до 9999';

  @override
  String get arenaErrorReps => 'Введи повторы от 1 до 100 000';

  @override
  String get arenaErrorLoad => 'Введи вес от 0,25 до 1000 кг';

  @override
  String get arenaErrorLoadStep => 'Вес — с шагом 0,25 кг';

  @override
  String get arenaErrorDistance => 'Введи дистанцию от 1 до 1 000 000 м';

  @override
  String get arenaErrorCalories => 'Введи калории от 1 до 100 000';

  @override
  String get arenaErrorNoteTooLong => 'Заметка слишком длинная';

  @override
  String get arenaErrorNotFound => 'Тренер выключил этот комплекс';

  @override
  String get arenaErrorInvalidScore => 'Результат не принят. Проверь значение';

  @override
  String get arenaErrorProgramChanged =>
      'Программа обновилась. Значение сохранено — проверь день и отправь снова';

  @override
  String get arenaErrorLocked => 'Сначала внеси свой результат';

  @override
  String get arenaErrorOwnResult => 'Себе 🔥 поставить нельзя';

  @override
  String arenaRevealPlace(String title) {
    return '$title · ваше место';
  }

  @override
  String get arenaRevealGold => 'Золото!';

  @override
  String get arenaRevealSilver => 'Серебро!';

  @override
  String get arenaRevealBronze => 'Бронза!';

  @override
  String arenaRevealBetterThan(int percent) {
    return 'Лучше $percent% атлетов программы';
  }

  @override
  String get arenaRevealYourResult => 'Ваш результат';

  @override
  String arenaRevealToNext(int rank, String name) {
    return 'До $rank-го места ($name)';
  }

  @override
  String arenaRevealLeader(String name) {
    return 'Лидер ($name)';
  }

  @override
  String get arenaRevealOpenLeaderboard => 'Открыть рейтинг';

  @override
  String get arenaRevealDone => 'Готово';

  @override
  String get arenaNotifyTitle => 'Сообщить, если вас обгонят?';

  @override
  String get arenaNotifyPushHint => 'Настраивается в профиле';

  @override
  String get arenaNotifyTelegramHint => 'Уведомления приходят в Telegram';

  @override
  String get arenaNotifyPushAction => 'Включить';

  @override
  String get arenaNotifyTelegramAction => 'Привязать';

  @override
  String arenaOfTotal(int total) {
    return 'из $total';
  }

  @override
  String get saveAction => 'Сохранить';

  @override
  String get doneAction => 'Готово';

  @override
  String get todayTitle => 'Сегодня';

  @override
  String todayWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String todayWeekWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки на неделе',
      many: '$count тренировок на неделе',
      few: '$count тренировки на неделе',
      one: '$count тренировка на неделе',
      zero: 'На неделе без тренировок',
    );
    return '$_temp0';
  }

  @override
  String get todayWeekLegendWorkout => 'тренировка';

  @override
  String get todayWeekLegendSticker => 'стикер';

  @override
  String get todayWeekLegendTap => 'тап по дню — подробности';

  @override
  String get todayStickerHint => 'Нажми на день, чтобы приклеить стикер';

  @override
  String get todayWeekError => 'Не удалось загрузить неделю';

  @override
  String get todayWeekPrevious => 'Предыдущая неделя';

  @override
  String get todayWeekNext => 'Следующая неделя';

  @override
  String get todayMyStickerLabel => 'Мой стикер · сегодня';

  @override
  String get todayNextWorkoutLabel => 'Следующая тренировка';

  @override
  String todayNextWorkoutProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String todayNextWorkoutDay(int week, int day) {
    return 'Неделя $week · День $day';
  }

  @override
  String get todayNextWorkoutOpen => 'Открыть тренировку';

  @override
  String get todayNextWorkoutOpenProgram => 'Открыть программу';

  @override
  String get todayNextWorkoutNoProgram => 'Тренер ещё не назначил программу';

  @override
  String get todayNextWorkoutFinished =>
      'Программа пройдена — тренер назначит следующую';

  @override
  String get todayNextWorkoutNoTrainer => 'Пока нет тренера';

  @override
  String get todayNextWorkoutNoTrainerBody =>
      'Введите код тренера, чтобы получить программу';

  @override
  String get todayNextWorkoutEnterCode => 'Ввести код тренера';

  @override
  String get todayNextWorkoutError =>
      'Не удалось загрузить следующую тренировку';

  @override
  String get todayHealthBody => 'Шаги, активные калории и сон — прямо здесь';

  @override
  String get todayArenaTitle => 'Арена · с прошлого раза';

  @override
  String get todayArenaAll => 'Все';

  @override
  String todayArenaRank(int rank, int total) {
    return 'теперь #$rank из $total';
  }

  @override
  String todayArenaReactions(int count) {
    return '+$count 🔥';
  }

  @override
  String get todayLastReplyTitle => 'Последний ответ тренера';

  @override
  String get todayLastReplyError => 'Не удалось загрузить ответы тренера';

  @override
  String get todayErrorNetwork => 'Нет сети. Проверьте интернет и повторите.';

  @override
  String get todayErrorServer => 'Сервис временно недоступен. Повторите позже.';

  @override
  String get todayErrorTooManyRequests =>
      'Слишком много запросов. Подождите минуту и повторите.';

  @override
  String get todayErrorSession => 'Сессия истекла. Войдите снова.';

  @override
  String get todayErrorGeneric => 'Что-то пошло не так. Повторите.';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarPrevMonth => 'Предыдущий месяц';

  @override
  String get calendarNextMonth => 'Следующий месяц';

  @override
  String get calendarLegendWorkout => 'тренировка';

  @override
  String get calendarLegendArena => 'Арена';

  @override
  String get calendarLegendAwaiting => 'ждёт ответа';

  @override
  String get calendarLegendSticker => 'мой стикер';

  @override
  String get calendarError => 'Не удалось загрузить календарь';

  @override
  String get calendarErrorNotFound => 'Эта отметка больше недоступна';

  @override
  String calendarDayWorkoutsA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировка',
      zero: 'без тренировок',
    );
    return '$_temp0';
  }

  @override
  String get calendarDayAwaitingA11y => 'ждёт ответа тренера';

  @override
  String get calendarDayTodayA11y => 'сегодня';

  @override
  String get calendarSheetMySticker => 'Мой стикер · видите только вы';

  @override
  String get calendarSheetWorkouts => 'Тренировка · видит тренер';

  @override
  String get calendarSheetNoWorkouts => 'В этот день тренировок не отмечено';

  @override
  String calendarCompletionWeekDay(int week, int day) {
    return 'Неделя $week · День $day';
  }

  @override
  String get calendarCompletionYourReview => 'Ваш отзыв';

  @override
  String get calendarCompletionAwaiting => 'Ждёт ответа тренера';

  @override
  String get calendarCompletionOpenDay => 'Открыть день';

  @override
  String calendarCompletionArenaRank(String title, int rank, int total) {
    return '🏆 $title · #$rank из $total';
  }

  @override
  String calendarCompletionArenaTitle(String title) {
    return '🏆 $title';
  }

  @override
  String get stickerAdd => 'Приклеить стикер';

  @override
  String stickerA11y(String text) {
    return 'стикер: $text';
  }

  @override
  String get stickerEditorHint => 'Планы, напоминания, своя активность…';

  @override
  String get stickerEditorDone => 'Готово';

  @override
  String get stickerEditorRemove => 'Отклеить';

  @override
  String get stickerEditorRemoveTitle => 'Отклеить стикер?';

  @override
  String get stickerEditorRemoveBody => 'Он пропадёт с недели и из календаря.';

  @override
  String get stickerEditorCancel => 'Отмена';

  @override
  String stickerEditorCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get stickerEditorIcons => 'Эмодзи';

  @override
  String get stickerEditorColors => 'Цвет';

  @override
  String get stickerColorYellow => 'Жёлтый';

  @override
  String get stickerColorLime => 'Салатовый';

  @override
  String get stickerColorSky => 'Голубой';

  @override
  String get stickerColorPink => 'Розовый';

  @override
  String get stickerColorViolet => 'Фиолетовый';

  @override
  String get stickerIconRun => 'Бег';

  @override
  String get stickerIconSwim => 'Плавание';

  @override
  String get stickerIconFootball => 'Футбол';

  @override
  String get stickerIconYoga => 'Йога';

  @override
  String get stickerIconBike => 'Велосипед';

  @override
  String get stickerIconGym => 'Зал';

  @override
  String get stickerIconHike => 'Поход';

  @override
  String get stickerIconBirthday => 'День рождения';

  @override
  String get stickerIconWeight => 'Взвешивание';

  @override
  String get stickerIconSleep => 'Сон';

  @override
  String get stickerIconTarget => 'Цель';

  @override
  String get stickerIconSparkles => 'Искры';

  @override
  String get stickerErrorOffline => 'Нет сети, стикер не сохранён';

  @override
  String get stickerErrorInvalid =>
      'Стикер не сохранён: текст от 1 до 200 символов';

  @override
  String get stickerErrorGeneric => 'Не удалось сохранить стикер. Повторите.';

  @override
  String get remindersTitle => 'Уведомления';

  @override
  String get remindersChannelLabel => 'Куда приходят уведомления';

  @override
  String get remindersChannelPush => 'Push-уведомления';

  @override
  String get remindersChannelTelegram => 'В Telegram';

  @override
  String get remindersChannelNone => 'Никуда — привяжите Telegram';

  @override
  String get remindersChannelAndroidNone =>
      'Привяжите Telegram, чтобы получать уведомления';

  @override
  String get remindersChannelPushOff => 'Push на этом iPhone выключены';

  @override
  String get remindersChannelEnablePush => 'Включить push';

  @override
  String get remindersChannelLinkTelegram => 'Привязать Telegram';

  @override
  String get remindersCategoriesLabel => 'О чём сообщать';

  @override
  String get remindersCategoriesNote => 'Действует и для push, и для Telegram';

  @override
  String get remindersCategoryTrainerReplies => 'Ответы тренера';

  @override
  String get remindersCategoryProgramUpdates =>
      'Новая или обновлённая программа';

  @override
  String get remindersCategoryLeaderboardNew => 'Новые комплексы Арены';

  @override
  String get remindersCategoryLeaderboardOvertaken => 'Вас обогнали';

  @override
  String get remindersCategoryLeaderboardReactions => '🔥 на ваши результаты';

  @override
  String get remindersWorkoutLabel => 'Напоминание о тренировке';

  @override
  String get remindersWorkoutSwitch => 'Напоминать о тренировке';

  @override
  String get remindersWorkoutNote =>
      'Работает на этом телефоне. В программе нет дат — выберите дни, когда тренируетесь.';

  @override
  String get remindersWorkoutDays => 'Дни';

  @override
  String get remindersWorkoutTime => 'Время';

  @override
  String get remindersTimeHours => 'Часы';

  @override
  String get remindersTimeMinutes => 'Минуты';

  @override
  String get remindersTimeIncrease => 'Больше';

  @override
  String get remindersTimeDecrease => 'Меньше';

  @override
  String get remindersTimeAm => 'AM';

  @override
  String get remindersTimePm => 'PM';

  @override
  String get remindersPermissionDenied =>
      'Уведомления для Mentorix выключены. Включите их в настройках системы.';

  @override
  String get remindersChannelName => 'Напоминания о тренировке';

  @override
  String get remindersNotificationTitle => 'Пора тренироваться';

  @override
  String get remindersNotificationBody =>
      'Следующая тренировка ждёт в Mentorix';

  @override
  String healthOfferTitle(String source) {
    return 'Подключить $source';
  }

  @override
  String get healthOfferBody =>
      'Шаги, калории и сон — на главном экране, графики — в «Прогрессе».';

  @override
  String get healthOfferPrivacy =>
      'Только чтение. Итоги по дням хранятся на сервере Mentorix. Тренер увидит их, только если вы сами откроете ему доступ в профиле.';

  @override
  String get healthMetricSteps => 'Шаги';

  @override
  String get healthMetricEnergy => 'Активные калории';

  @override
  String get healthMetricHeartRate => 'Пульс';

  @override
  String get healthMetricSleep => 'Сон';

  @override
  String get healthMetricWeight => 'Вес';

  @override
  String get healthConnectAction => 'Подключить';

  @override
  String get healthLaterAction => 'Позже';

  @override
  String get healthStatusConnected => 'Подключено';

  @override
  String get healthStatusNotConnected => 'Не подключено';

  @override
  String healthSyncedAt(String when) {
    return 'Синхронизация: $when';
  }

  @override
  String get healthSyncing => 'Синхронизация…';

  @override
  String get healthSyncNever => 'Синхронизации ещё не было';

  @override
  String get healthSyncFailed =>
      'Не удалось синхронизировать. Потяни вниз, чтобы повторить.';

  @override
  String get healthReadLabel => 'Что читаем · 30 дней';

  @override
  String get healthHasData => 'есть данные';

  @override
  String get healthNoData => 'нет данных';

  @override
  String get healthPermissionsHintIos =>
      'Разрешения меняются в приложении «Здоровье»: фото профиля → «Приложения» → Mentorix. Mentorix ничего не записывает в Health.';

  @override
  String get healthPermissionsHintAndroid =>
      'Разрешения меняются в Health Connect: «Разрешения приложений» → Mentorix. Mentorix ничего туда не записывает.';

  @override
  String get healthSharingRow => 'Кто из тренеров видит данные';

  @override
  String healthSharingCount(int count, int total) {
    return '$count из $total';
  }

  @override
  String get healthGoalTitle => 'Цель по шагам';

  @override
  String get healthDisconnectAction => 'Отключить Health';

  @override
  String get healthDisconnectTitle => 'Отключить Health?';

  @override
  String get healthDisconnectBody =>
      'Новые данные перестанут приходить. То, что уже на сервере, останется.';

  @override
  String get healthDisconnectConfirm => 'Отключить';

  @override
  String get healthDeleteAction => 'Удалить данные Health с сервера';

  @override
  String get healthDeleteTitle => 'Удалить данные Health?';

  @override
  String get healthDeleteBody =>
      'Все дни исчезнут с сервера, тренеры их больше не увидят, а Health отключится. На телефоне данные останутся.';

  @override
  String get healthDeleteConfirm => 'Удалить';

  @override
  String get healthDeleted => 'Данные Health удалены с сервера';

  @override
  String get healthTodayEnergy => 'Активные';

  @override
  String healthKcal(String value) {
    return '$value ккал';
  }

  @override
  String healthSleepValue(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String healthBpm(int value) {
    return '$value уд/мин';
  }

  @override
  String healthKg(String value) {
    return '$value кг';
  }

  @override
  String healthWeightChange(String value) {
    return '$value кг за период';
  }

  @override
  String get healthSegmentWorkouts => 'Тренировки';

  @override
  String get healthSegmentHealth => 'Здоровье';

  @override
  String get healthPeriodWeek => 'Неделя';

  @override
  String get healthPeriodMonth => 'Месяц';

  @override
  String healthGoalShort(String value) {
    return 'цель $value';
  }

  @override
  String get healthAveragePerDay => 'в среднем за день';

  @override
  String get healthRestingHeartRate => 'Пульс покоя';

  @override
  String get healthLastWeight => 'последнее взвешивание';

  @override
  String get healthEmptyTitle => 'Данных пока нет';

  @override
  String get healthEmptyBody =>
      'Проверь, что для Mentorix разрешено чтение, и потяни вниз, чтобы обновить.';

  @override
  String healthVisibleTo(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Тренеры $names видят эти данные',
      one: 'Тренер $names видит эти данные',
    );
    return '$_temp0';
  }

  @override
  String get healthVisibleToNobody => 'Тренеры не видят эти данные';

  @override
  String get healthVisibleChange => 'Изменить';

  @override
  String get healthErrorNotInstalled =>
      'Установи или обнови Health Connect и попробуй ещё раз.';

  @override
  String get healthErrorNotSupported =>
      'На этом устройстве Health Connect не работает.';

  @override
  String get healthErrorDenied =>
      'Доступ не выдан. Разреши чтение в Health Connect: «Разрешения приложений» → Mentorix.';

  @override
  String get healthErrorRead => 'Health не отвечает. Попробуй ещё раз.';
}
