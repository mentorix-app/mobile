# Решения сборки v1.0 (оркестратор)

Сборка веток `feat/v1-shell`, `feat/v1-timer`, `feat/v1-program`, `feat/v1-arena`,
`feat/v1-today` в `main` и подключение экранов к роутеру. Решения зон — в
`decisions-<зона>.md`.

## Слияние

- I-01. Порядок: shell → timer → program → arena → today, потом вторая партия shell
  (glass-обёртки, «назад» на «Тренировки»). Конфликты были только там, где ветки
  дописывали в конец одних файлов: ARB (объединены, ключи всех зон сохранены,
  `flutter gen-l10n` заново), `pubspec.yaml` (объединён список пакетов: `wakelock_plus`,
  `flutter_local_notifications`, `timezone`, `flutter_timezone`, `audioplayers`),
  `AndroidManifest.xml` (оба приёмника `flutter_local_notifications`, разрешения
  напоминаний), `build.gradle.kts` (desugaring один раз).

## Подключение

- I-02. Связка дня с таймером и Ареной — `lib/core/router/day_integration.dart`:
  фичи друг о друге не знают, `DayScreenActions` собирается в роутере по флагам
  `timers` / `arena`.
- I-03. Таймер S-13 — маршрут `/trainers/:trainerId/days/:dayKey/timer` поверх оболочки,
  `DayBlockRef` в `extra` с `redirect`-проверкой. «Записать результат» на итоге таймера
  есть только у блока с `leaderboard`: таймер закрывается и открывает S-17 с итогом
  (`ArenaTimerResult`).
- I-04. Арена: `/arena` — табло S-15, `/arena/:leaderboardId` — рейтинг S-16 внутри
  вкладки, `/arena/:leaderboardId/reveal` — S-18 поверх оболочки (`ArenaRevealArgs` в
  `extra`, без него — рейтинг). Переход в день из Арены — `context.go` (другая вкладка).
  «Нет тренера» на табло — только при загруженном пустом списке тренеров.
- I-05. «Прогресс» (S-19): корень вкладки — `ProgressCalendarScreen`: сверху переход к
  статистике каждого тренера (S-20), ниже календарь месяца с выбранным днём. Сегмента
  «Здоровье» нет до F5. При выключенном флаге `today` — прежний выбор тренера.
- I-06. S-27 подключён в `/profile/notifications`, «Сегодня» — корень `/`, «Арена с
  прошлого раза» ведёт в рейтинг (только при флаге `arena`).
- I-07. DI: `registerTimerFeature`, `registerArenaFeature`, `registerTodayFeature` в
  `configureDependencies()` после репозиториев программы; `LocalNotifications` —
  в `main()` до `runApp` (I-13). Фейки Арены и «Сегодня» включены по умолчанию
  (`ARENA_FAKE`, `TODAY_FAKE_DATA`), сводки тренеров — `USE_FAKE_DATA` (по умолчанию
  выключен).
- I-08. `ProgramFrame` по умолчанию возвращает на `/trainers`, а не на «Сегодня».
- I-09. `widget_test.dart`: при включённых флагах `today`/`arena` обвязка регистрирует
  обе фичи на фейках; сценарий пяти вкладок проверяет настоящие «Сегодня» и табло.

- I-10. Общие обёртки вместо временных в фичах: `AppButton` (виды `glass` /
  `primary` / `arena`, `expand: false` — по ширине подписи), `AppConfirmDialog` (+ `body`,
  `barrierDismissible`, прокрутка `AppDialogScrollBody` при крупном шрифте),
  `AppSegmentedControl`, `AppSwitchTile`. `TimerGlassButton`, `TimerSegmentedControl`,
  `ProgramGlassButton`, `ArenaActionButton`, `TimerExitDialog` удалены. Своими остаются
  виды, которых у общих нет: выбираемые чипы (`ReminderDayChip`, `StickerEmojiRow`),
  круглая кнопка таймера `TimerCircleButton`, прокручиваемые сегменты
  `ArenaProgramFilter`.
- I-11. Палитры `program_palette.dart`, `arena_palette.dart`, `today_palette.dart`
  удалены — цвета из `context.themeExt.brand`. Недостающие токены сначала добавлены в
  `globals.css`: `on-brand`, `on-medal`, `sticker-outline`, `sticker-shadow`,
  `sticker-fold-shade`, `sticker-fold-paper`.
- I-12. Константы фич перенесены в общие: ключи → `StorageKeys`, пути → `ApiEndpoints`,
  коды Арены → `ApiErrorCodes`. Строки ключей не менялись — сохранённое читается.
  `ApiEndpoints.clientSticker(dayKey)` принимает готовую дату `YYYY-MM-DD`: ядро не
  зависит от фичи календаря. Ключ `today_sticker_hint_shown` не перенесён — подсказки
  MOB-6.3 в коде нет, заведём вместе с ней.
- I-13. Один `LocalNotifications` (`lib/core/notifications/`): плагин, часовой пояс,
  реестр id; инициализация один раз в `main()`, таймер и напоминания берут экземпляр из
  `get_it`. Исправляет BUGS №5 (общие id 7100) и №6 (сброс `tz.local` в UTC второй
  инициализацией).
- I-14. Числа из виджетов v1.0 вынесены: размеры — `AppDimens`, прозрачность — шкала
  `AppOpacity` (9 ступеней вместо 18 разных чисел: 0.14 → 0.12, 0.18 → 0.16,
  0.22/0.25 → 0.2, 0.3/0.4/0.45-граница → 0.35, 0.6/0.7 → 0.75, 0.85 → 0.9), шрифт
  14 sp (его нет в `globals.css`) → `bodySmall` 13 sp в сегментах и тексте диалога,
  кнопка — `titleLarge` (16 sp, w600, как было). Сведены к шкале и мелкие
  отклонения: кнопки 50 → 48, зазоры 3/10 → 2/8, скелетоны 88/112/180 → 96/120/160,
  радиусы 12/20 → `AppRadii.xl`/`xl2`. Затемнение под диалогом —
  `colorScheme.scrim` × `AppOpacity.scrim` (0.54, как `black54`), белый на бренде —
  токен `on-brand`.
- I-15. Запросы с двумя и больше query-параметрами — request-модели:
  `CompletionsRangeRequest` (RFC 3339, UTC) и `StickersRangeRequest` (`YYYY-MM-DD`).
  Тела запросов пока `Map` (Арена, вход, отметка дня).
- I-16. Health (F5): цели колец — шаги 8 000 (меняются), калории 500, сон 8 ч (не меняются);
  «Неделя» и «Месяц» — последние 7 и 30 дней, а не календарные; при первой синхронизации дни
  без данных не отправляются; подключение хранится на телефоне отдельно для каждого аккаунта;
  «Что читаем» показывает наличие данных за 30 дней, а не разрешение (iOS его не сообщает).
- I-17. Интерфейс матовый, Liquid Glass — только у нижней панели (решение пользователя,
  2026-12-27). Из Addicted Gym взяты подходы, цвета и размеры — токены Mentorix: листы →
  `AppSheet`, `AppSheetFrame`, `AppActionSheet`; кнопки диалога рядом или столбиком →
  `AppDialogActions`; подбор размера подписи в панели; длительности → `AppMotion`;
  `WorkoutsChangedSignal` → `ClientActivityCubit`; детали поверх вкладок; подтверждение
  выхода → `LogoutDialog`. Въезд экрана при смене вкладки (`ShellBranchContainer`) — своё: в
  Addicted Gym анимируется только пилюля панели.
- I-18. Место в рейтинге везде показывается среди закрывших (`submitted_count`), а не среди
  всех участников.
- I-19. Обращение к пользователю — на «вы» во всех текстах; межбуквенный интервал — 0.
- I-20. Из Addicted Gym взяты сворачиваемая шапка профиля, строка времени и выбор даты —
  подход, а не цвета. Родные для платформы — выбор времени и даты, переключатель, индикатор,
  обновление свайпом; листы, диалоги, кнопки и сегменты — общие матовые.
- I-21. Листы — по содержимому, не выше 90 % экрана, с крестиком.
- I-22. Топ-3 в карточке Арены — столбиком, а не в ряд: имя видно целиком.

## Не сделано при сборке (следующий этап)

- Офлайн-кэш программы (MOB-7.3, `OfflineReadCacheInterceptor`) не подключён к `Dio`;
  при подключении — `clear()` при выходе и удалении аккаунта.
- Сделано 2026-12-26: статус комплекса в дне, «Арена с прошлого раза», повторный ввод
  после `409 program_changed`, бейдж вкладки, фото в Арене, настоящий API по умолчанию.
- `TrainersList`/`TrainerCard` в `lib/features/workout` больше не используются.
