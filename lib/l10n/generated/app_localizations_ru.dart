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
  String get blockTypeLadder => 'Лесенка';

  @override
  String get blockTypeDeathBy => 'Death By';

  @override
  String get blockTypeSuperset => 'Суперсет';

  @override
  String get blockTypeComplex => 'Комплекс';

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
  String get todayHealthTitleIos => 'Подключить Apple Health';

  @override
  String get todayHealthTitleAndroid => 'Подключить Health Connect';

  @override
  String get todayHealthBody => 'Шаги, активные калории и сон — прямо здесь';

  @override
  String get todayHealthSoon => 'Скоро';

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
  String get calendarSheetMySticker => 'Мой стикер · видишь только ты';

  @override
  String get calendarSheetWorkouts => 'Тренировка · видит тренер';

  @override
  String get calendarSheetNoWorkouts => 'В этот день тренировок не отмечено';

  @override
  String calendarCompletionWeekDay(int week, int day) {
    return 'Неделя $week · День $day';
  }

  @override
  String get calendarCompletionYourReview => 'Твой отзыв';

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
  String get remindersChannelPushOff => 'Push выключены в настройках iPhone';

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
  String get remindersCategoryLeaderboardOvertaken => 'Тебя обогнали';

  @override
  String get remindersCategoryLeaderboardReactions => '🔥 на твои результаты';

  @override
  String get remindersWorkoutLabel => 'Напоминание о тренировке';

  @override
  String get remindersWorkoutSwitch => 'Напоминать о тренировке';

  @override
  String get remindersWorkoutNote =>
      'Работает на этом телефоне. В программе нет дат — выбери дни, когда тренируешься.';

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
}
