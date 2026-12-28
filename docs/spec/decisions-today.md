# Решения ветки feat/v1-today

Зона: `lib/features/today/`, `calendar/`, `stickers/`, `reminders/` (+ тесты). Экраны
S-08, S-19, S-22, S-27, S-32; F6, F7, F10 (календарь), MOB-7.3, локальные напоминания F3.

## Что временно и куда переносится после слияния

| Что | Где сейчас | Куда | Почему так |
|---|---|---|---|
| Цвета бренда и стикеров (`brand-navy`, `brand-sky(-light)`, `brand-lime`, `medal-gold`, `sticker-*`, `sticker-ink`) | `today/presentation/theme/today_palette.dart` | `globals.css` → `AppColors`/`AppLightColors` → `context.themeExt` (ветка shell) | Тема — зона shell. Значения строго из раздела 5 спеки; `onBrandNavy #F8FAFC` и `link/successText` для светлой темы — из концепта/раздела 5. `TODO(today)` в файле |
| Радиус стикера 20, обводка 4, размеры мини-стикера | `stickers/presentation/widgets/sticker_metrics.dart` | токены стикера в теме | Раздел 5: «Большой стикер … радиус 20» — в `globals.css` нет |
| Пути BE-10.1/10.4 и BE-6.2…6.4 | `calendar/data/completions_endpoints.dart`, `stickers/data/stickers_endpoints.dart` | `ApiEndpoints` | `api_endpoints.dart` правят несколько веток — избегаем конфликта |
| Ключи хранения | `today/data/cache/today_storage_keys.dart`, `reminders/data/reminders_storage_keys.dart` | `StorageKeys` | то же |
| Регистрация DI | `today/today_feature.dart` → `registerTodayFeature(GetIt)` | вызов из `configureDependencies()` | `service_locator.dart` не трогаем |
| Glass-кнопки, диалог, переключатель | `Glass*` пакета `liquid_glass_widgets` напрямую (`GlassButton.custom`, `GlassIconButton`, `GlassSwitch`, `GlassDialog.show`, `GlassSheet.show`, `GlassSegmentedControl`) | общие обёртки `AppButton`, `AppConfirmDialog` и т. п. из `lib/core` (переносит shell) | Своих обёрток с теми же именами не заводили. Исключение — `GlassSwitchTile`, `ReminderDayChip`, `TodayBlockError` (строки экрана, не базовые обёртки) |
| Навигация в другие вкладки | `calendar/presentation/calendar_navigation.dart` (`context.go(RouteNames…)`) | маршруты shell | при переносе путей правится один файл |

## Данные

- **Fake за флагом.** `TodayDataConfig.useFakeData` = `--dart-define=TODAY_FAKE_DATA`,
  по умолчанию `true`, пока BE-6 и BE-10 не вышли на stage. **Перед релизом переключить
  на `false` по умолчанию** (TODO в `today_data_config.dart`). `FakeCompletionsDataSource`
  и `FakeStickersDataSource` — по контракту спеки, Fake-стикеры проверяют R-6.2/R-6.3.
- Модели — snake_case строго по контракту, терпимый разбор через `JsonReading` фичи
  workout (только чтение): неизвестные поля игнорируются, `null` → значение по
  умолчанию, элемент без `completion_id`/`completed_at` (без `date` у стикера) пропускается.
- Неизвестные `icon`/`color` стикера (набор расширяется на сервере, D-29) — ✨ и жёлтый,
  стикер не теряется.
- Ошибки — sealed `CompletionsFailure`, `StickerFailure`, `TodayFailure`; ветвление по
  `code` (`rate_limited`, `invalid_token`, …), неизвестный `code` — по статусу.
  Текст — расширения `*FailureMessage` с исчерпывающим `switch`.
- Кэш отметок в памяти по диапазону (MOB-10.3); pull-to-refresh — `force`.
- Стикеры: оптимистичное сохранение в репозитории (`changes` — broadcast-поток):
  изменение сразу видно на неделе, в календаре и в листе дня; ошибка — откат и текст в
  редакторе, редактор остаётся открытым с текстом (MOB-6.6). Ошибка в листе показана
  строкой в самом листе, а не `AppSnackBar`: снэкбар корневого `Scaffold` оказался бы
  под листом.
- Отметки и стикеры на полосе недели копятся по просмотренным неделям — соседняя неделя
  при свайпе уже с точками, «Мой стикер · сегодня» не пропадает при листании.
- «Следующая тренировка» — через свой интерфейс `NextWorkoutSource` и адаптер
  `WorkoutNextWorkoutSource` над существующим `WorkoutRepository` (+ `FindNextWorkoutDay`),
  `lib/features/workout` не менялся. Упавшая программа одного тренера карусель не
  роняет — карточка пропускается. 🏆 с названием комплекса на карточке — после BE-0.2
  (поле блока `leaderboard`, модель меняет ветка program).
- «Арена · с прошлого раза» — интерфейс `ArenaChangesSource`; сейчас
  `EmptyArenaChangesSource` (блок скрыт). Адаптер к данным Арены и дельте D-22 —
  после слияния с веткой arena.
- Health — карточка-заглушка «Подключить … · Скоро» без действия (F5 не в этой ветке).

## MOB-7.3: чтение без сети

`OfflineReadCacheInterceptor` (`today/data/cache/`) — перехватчик `Dio`, а не правка
`WorkoutRemoteDataSource`: успешные `GET /client/trainers`,
`/client/trainers/{id}/program`, `/client/completions`, `/client/stickers` сохраняются
в `shared_preferences` (не секреты, кэш — по таблице CLAUDE.md), при **сетевой** ошибке
тот же запрос отвечает сохранённым телом, модели программы разбирают его как обычно.
4xx/5xx не подменяются. Включение: `apiDio.interceptors.add(GetIt.I<OfflineReadCacheInterceptor>())`
после `AuthInterceptor`; при выходе и удалении аккаунта — `clear()` (в кэше данные
пользователя). Сейчас не подключён — подключает оркестратор в `dio_factory`/DI.

## Напоминания (F3 `workout_reminders`)

- `flutter_local_notifications` 23.0.4 + `timezone` + `flutter_timezone`, подход —
  `NotificationService` Addicted Gym: по уведомлению на день недели,
  `DateTimeComponents.dayOfWeekAndTime`, `inexactAllowWhileIdle` (точные будильники не
  нужны). Идентификаторы **7100–7106**; таймер при сборке переехал на 7200–7219 (BUGS №5, I-13).
- Разрешение спрашивается при включении напоминания, не на старте; отказ —
  напоминание остаётся выключенным, предупреждение. `init()` только часовой пояс и плагин.
- Без тренеров с программой напоминание не ставится: `NextWorkoutCubit` после загрузки
  вызывает `RemindersRepository.syncWithPrograms(hasProgram:)`.
- Текст уведомления — по языку устройства (`PlatformDispatcher.locale`); у
  `LocalNotificationsReminderScheduler` есть параметр `locale` — оркестратор может
  передать язык из `LocaleCubit`.
- Категории S-27 — пока в `shared_preferences` (до BE-3.2), ключи = поля API.
- Канал S-27 (D-17): iOS + разрешение → «Push»; иначе Telegram привязан → «В Telegram»;
  иначе «Никуда — привяжите Telegram» (Android — «Привяжите Telegram…»). Регистрация
  APNs-токена (MOB-3.1) здесь не делалась.

## Что взято из Addicted Gym

- `HistoryCalendarCubit` → `CalendarMonthCubit`: отбрасывание ответа старого месяца после
  быстрого листания, «вперёд» не дальше текущего месяца.
- `HistoryCalendar` → `MonthCalendarCard`: понедельник первым, подписи дней через
  `DateFormat.E` от известного понедельника, свайп листает месяц, `AnimatedSwitcher`,
  «вперёд» бледнеет на месте.
- `ReminderTimePicker` + `TimeSpinnerColumn` → то же в `reminders/presentation/widgets`:
  время на месте, шаг 5 минут, перекат через полночь, 12/24 часа по языку; AM/PM —
  `GlassSegmentedControl`.
- `ProfileDayChip` → `ReminderDayChip` (`GlassButton.custom` в `Expanded`).
- `profile_reminders_tile` → `GlassSwitchTile` (`GlassSwitch`).
- `app_confirm_dialog` → `GlassDialog.show` с `GlassDialogAction` для «Отклеить».
- `NotificationService` → планировщик напоминаний (см. выше).
- Цвета, шрифты и размеры — только токены Mentorix.

## Отступления и упрощения

- Одноразовая подсказка «Нажми на день, чтобы приклеить стикер» (MOB-6.3) не сделана:
  под полосой всегда строка «Нажмите на день» (`todayWeekHint`; легенда «тренировка ·
  стикер · тап по дню — подробности» убрана после ревью 2026-12-28). Ключ
  `todayStickerHint` и `TodayStorageKeys.stickerHintShown` заведены.
- Флаг `stickers_enabled` (MOB-6.8, `GET /app/config`) не проверяется — конфиг
  приложения в этой ветке не делался.
- Календарь S-19 отдан как сливер `CalendarMonthView` + отдельный `CalendarScreen`;
  сегментов «Тренировки | Здоровье» и перехода к статистике тренера нет — это экран
  «Прогресс» (зона shell/program).
- Под календарём день не выбран, пока по нему не тапнули.
- Widget-тестов экранов нет (Liquid Glass в тестах требует инициализации пакета) —
  покрыты данные, кубиты, перехватчик.
