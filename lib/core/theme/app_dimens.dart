/// Размеры элементов: кнопки, иконки, линии, маркеры, аватары, ячейки,
/// скелетоны. Отступы — [AppSpacing], радиусы — [AppRadii]; здесь всё
/// остальное, что раньше стояло числом в виджете.
///
/// В `globals.css` этих значений нет (там цвета, радиусы и шрифты), это решение
/// приложения, как и шкала `AppSpacing`. Новое значение сначала появляется
/// здесь, в виджете — только имя.
abstract final class AppDimens {
  // --- кнопки и поля ---------------------------------------------------------

  /// Основная кнопка экрана, нижняя панель действия.
  static const double buttonHeight = 56;

  /// Кнопка в карточке «Следующая тренировка», в листе стикера.
  static const double buttonHeightMd = 48;

  /// Кнопки в карточках, сегменты, чипы дней — минимальная зона нажатия iOS.
  static const double buttonHeightCompact = 44;

  /// Маленькая кнопка в строке («Повторить», «Открыть день»).
  static const double buttonHeightSm = 40;

  /// Сегмент `AppSegmentedControl` и отступ плашки от края дорожки.
  static const double segmentHeight = 38;
  static const double segmentInset = 2;

  /// Предел ширины колонки форм, профиля и настроек: на планшете строки не
  /// растягиваются на весь экран.
  static const double contentMaxWidth = 560;

  /// Предел ширины диалога.
  static const double dialogMaxWidth = 340;

  /// Барабан даты и времени iOS: в строке настроек и в листе.
  static const double wheelHeight = 180;
  static const double wheelSheetHeight = 220;

  /// Нижний лист: доля высоты экрана, выше которой он не поднимается, и ширина на
  /// планшете (как у Material).
  static const double sheetMaxHeightFactor = 0.9;
  static const double sheetMaxWidth = 640;

  /// Крестик листа: сам кружок; зона нажатия — [buttonHeightCompact].
  static const double sheetCloseButton = 32;

  /// Полоса прогресса программы (`AppProgressBar`).
  static const double progressBar = 6;

  /// Сколько поля показать вокруг курсора, когда открылась клавиатура.
  static const double fieldScrollPadding = 96;

  /// Круглая кнопка управления таймером.
  static const double timerButton = 76;

  /// Переключатель `AppSwitch`.
  static const double switchWidth = 50;
  static const double switchHeight = 28;

  /// Ширина колонки часов и минут в выборе времени.
  static const double timeColumnWidth = 96;

  /// Горизонтальный отступ текста в поле ввода (по радиусу поля).
  static const double fieldPaddingH = 20;

  /// Радиус поля ввода — «пилюля» при высоте 56.
  static const double fieldRadius = 28;

  // --- иконки и эмодзи -------------------------------------------------------

  /// Уже этой ширины экрана текст и кнопка не встают в один ряд.
  static const double compactWidth = 360;

  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 18;
  static const double iconLg = 20;

  /// Иконка в круглой кнопке таймера.
  static const double iconXl = 30;

  /// Иконка-заглушка в пустом состоянии.
  static const double iconXxl = 32;

  /// Значок над текстом «пусто» и «ошибка» на всю страницу.
  static const double iconState = 40;

  /// Стрелки в колонке выбора времени.
  static const double iconSpinner = 40;

  /// ▶ поверх превью видео.
  static const double iconPlay = 56;

  /// Иллюстрация на экране обязательного обновления.
  static const double illustration = 96;

  /// 🏆 в ячейке календаря.
  static const double emojiXs = 9;

  /// 🏆 в легенде календаря.
  static const double emojiSm = 11;

  /// 🏆 в карточке «Арена с прошлого раза».
  static const double emojiMd = 18;

  /// Эмодзи в выборе иконки стикера.
  static const double emojiLg = 22;

  // --- линии -----------------------------------------------------------------

  static const double hairline = 1;

  /// Выделенная граница: текущий день, выбранная ячейка, поле с фокусом.
  static const double borderEmphasis = 1.5;

  /// Обводка аватара поверх соседнего, толщина индикатора загрузки.
  static const double borderThick = 2;

  /// Белая обводка стикера.
  static const double stickerOutline = 4;

  /// Отступ от левого края до текста строки меню — под иконкой.
  static const double menuDividerIndent = 64;

  // --- маркеры и мелкие зазоры ----------------------------------------------

  /// Микрозазор меньше `AppSpacing.xs`: точки индикатора, рамка медали.
  static const double gapMicro = 2;

  /// Точка-маркер дня (результат, стикер).
  static const double dot = 6;

  /// Точка статуса в карточке и легенде.
  static const double dotMd = 8;

  /// Квадрат-образец в легенде календаря.
  static const double legendSwatch = 10;

  /// Радиус квадрата в легенде.
  static const double legendSwatchRadius = 2;

  // --- аватары, медали, ячейки -----------------------------------------------

  static const double avatarSm = 26;

  /// Подложка иконки в строке меню.
  static const double menuIconBox = 36;

  /// Значок камеры на аватаре профиля.
  static const double avatarBadge = 30;

  /// Строка настроек и профиля: одна высота у пункта меню, переключателя и выбора.
  static const double rowHeight = 52;

  /// Карточка-строка списка: тренер, день программы.
  static const double listCardHeight = 64;

  /// Строка сгруппированного списка (`AppMenuItem` с подписью и второй строкой).
  static const double menuRowHeight = 56;

  /// Предел ширины значения справа в строке списка: длиннее — многоточие.
  static const double menuValueMaxWidth = 160;

  static const double avatarLg = 72;

  /// Аватар в шапке профиля.
  static const double profileAvatar = 96;

  /// Медаль у строки в табло.
  static const double medalMd = 22;

  /// Медаль на экране раскрытия места.
  static const double medalLg = 72;

  /// Колонка места в строке рейтинга.
  static const double rankColumnWidth = 48;

  /// Ячейка дня в календаре месяца.
  static const double calendarDayCell = 38;

  /// Ячейка дня в полосе недели.
  static const double weekDayCell = 36;

  /// Радиус волны нажатия по ячейке недели.
  static const double weekDayInkRadius = 28;

  /// Образец цвета стикера.
  static const double stickerSwatch = 40;

  /// Радиус волны нажатия по образцу цвета.
  static const double stickerSwatchInkRadius = 26;

  /// Кольцо вокруг выбранного цвета стикера.
  static const double stickerSwatchRing = 3;

  // --- Health ----------------------------------------------------------------

  /// Кольцо показателя на «Сегодня».
  static const double healthRing = 56;
  static const double healthRingStroke = 6;

  /// Столбцы шагов и сна в «Прогресс → Здоровье».
  static const double healthChart = 120;
  static const double healthBarMaxWidth = 24;

  /// Самый низкий столбец: день с данными отличим от дня без них.
  static const double healthBarMinHeight = 2;

  /// Штрих линии цели и просвет между штрихами.
  static const double healthGoalDash = 4;

  // --- скелетоны -------------------------------------------------------------

  static const double skeletonLine = 14;
  static const double skeletonTitle = 28;
  static const double skeletonChip = 36;
  static const double skeletonText = 16;
  static const double skeletonHeading = 20;
  static const double skeletonRow = 48;
  static const double skeletonCardSm = 72;
  static const double skeletonCard = 96;
  static const double skeletonCardLg = 120;
  static const double skeletonHero = 160;

  /// Карточки, высота которых известна: скелетон → данные без скачка.
  static const double skeletonHealthToday = 133;
  static const double skeletonNextWorkout = 163;
  static const double skeletonArenaBoard = 191;

  static const double skeletonWidthSm = 120;
  static const double skeletonWidthMd = 160;
  static const double skeletonWidthLg = 220;

  // --- высота строки текста --------------------------------------------------

  /// Строка без интерлиньяжа: цифра в бейдже.
  static const double lineHeightSolid = 1;

  /// Плотный текст стикера.
  static const double lineHeightTight = 1.1;

  /// Текст диалога.
  static const double lineHeightRelaxed = 1.4;
}
