# Решения зоны shell (ветка `feat/v1-shell`, 2026-12-08)

Спорные места, которые зона shell (тема, роутер, оболочка, профиль, тренеры) решила сама.
Основа — `docs/spec/mobile-v1-spec.md` и `docs/spec/mobile-v1-concept.html`.

## Тема и токены

- **Фирменные токены** — в `globals.css` (блок «Brand tokens»), `AppBrandColors` и
  `AppBrandPalette`. В `AppThemeExtension` добавлено одно поле `brand`
  (`context.themeExt.brand.navy`), а не 18 полей: меньше правок в `copyWith`/`lerp` и
  меньше конфликтов при слиянии.
- **`brand-sky` для текста на светлом — `#0369A1` (sky-700), а не `#0284C7` из спеки**:
  `#0284C7` даёт на белом 4.1:1 — ниже AA 4.5:1. `#0369A1` — 5.9:1. Лайм для текста
  `#4D7C0F` — 5:1, как в спеке. В тёмной теме текст — `#38BDF8` и `#84CC16`.
- `brand-sky-deep` (`#0369A1`) — подложка под белую иконку в обеих темах: белое на
  `#0EA5E9` — 2.8:1 (меньше 3:1 для элементов).
- Плашки иконок профиля — только токены: доступ к Health — `brand.navy`, уведомления —
  `medalBronze` (ближе всего к оранжевому из концепта), Health — `destructive`,
  Telegram — `brand.skyDeep`, настройки — `chart3`. Своих HEX нет. Известное: белое на
  тёмном `destructive` (`#FF6467`) — около 2.9:1, чуть ниже 3:1.
- `CLAUDE.md` §0 и `docs/BRAND.md` обновлены: цвета логотипа в интерфейсе разрешены.

## Флаги

- `FeatureFlags` (`lib/core/config/feature_flags.dart`): `today`, `arena`, `health`,
  `timers`, `stickers`, `useFakeData`. Значения — `--dart-define` (`FEATURE_TODAY`, …,
  `USE_FAKE_DATA`), по умолчанию всё включено и данные настоящие (как у BE-8.1: нет
  переменной — `true`). Регистрируется в `get_it` синглтоном; роутер получает его
  параметром `createAppRouter(flags:)`. Когда появится `GET /app/config`, источник
  меняется, интерфейс остаётся.
- Флаги читаются **при создании роутера**: вкладки — ветки `StatefulShellRoute`, на лету их
  не поменять. Обновление флагов из конфига потребует пересоздать роутер (или
  применять при следующем запуске) — решить вместе с MOB-8.1.
- `stickers` добавлен, хотя в задаче не назывался: он есть в C-11.

## Оболочка

- Список вкладок — `ShellTab` (`lib/features/shell/presentation/shell_tab.dart`): один
  источник для веток роутера и кнопок панели. Выключенная вкладка исчезает целиком.
- «Сегодня» выключена — `/` ведёт на `/trainers` (отдельный `GoRoute` с `redirect`).
  Онбординг по-прежнему ведёт на `RouteNames.home` (`/`).
- Экраны вкладок собраны в `lib/core/router/tab_routes.dart` — **единственное место
  подключения** экранов других зон (заглушки Сегодня, Арена, S-26/S-27/S-28).
- Подписи у вкладок есть; кегль подписи ужимается, если самая длинная не влезает в слот
  (подход Addicted Gym). Иконки Material: `home`, `fitness_center`, `emoji_events`,
  `insights`, `person` — прежние иконки трёх вкладок сохранены.
- `RouteNames.isWorkoutLocation` теперь включает `/trainers` и `/arena`: до конца
  онбординга туда не попасть.
- `AppBackButton` по умолчанию возвращает на `/trainers` (экраны с ним — программа и день
  во вкладке «Тренировки»). `ProgramFrame` (зона program) передаёт `RouteNames.home`
  явно — поправит оркестратор. В тестовой обвязке `workout_app_harness.dart` добавлен
  маршрут `/trainers`.
- `InviteScreen` после принятого приглашения ведёт на `/trainers` (видна карточка нового
  тренера) — и в онбординге, и из «Добавить тренера по коду». «Пропустить» — по-прежнему
  на `/`.

## S-09 Тренеры

- Новый экран `TrainersScreen` (`lib/features/trainers`). **Список и его ошибки —
  прежний `TrainersCubit`** (зона program, общий с «Прогрессом», его создаёт оболочка);
  сводки программ — свой `TrainerSummariesCubit` уровня маршрута. Так не тронуты файлы
  `lib/features/workout`.
- Сводка — по контракту BE-0.4 (`avatar_url`, `program_summary`): модель терпимая,
  неизвестные поля игнорируются. **Ключа `program_summary` нет** (бэкенд без BE-0.4) —
  статус `unknown`, и сводка считается **из загруженной программы** тренера
  (`WorkoutRepository.program`): прогресс и «Далее». Даты последней отметки в программе
  нет — строка «Последняя тренировка» тогда не показывается. Ключ есть и `null` —
  «Тренер ещё не назначил программу».
- Сводки идут вторым запросом `GET /client/trainers` (первый — у `TrainersCubit`). Цена
  одного лишнего лёгкого запроса принята ради независимости от зоны program; после
  слияния можно отдавать оба из одного репозитория.
- Ошибка сводки пользователю не показывается: карточка остаётся рабочей (имя и переход).
  Ошибки — `WorkoutFailure` (эндпоинт и маппер общие со списком), а не свой
  `TrainersFailure`: эндпоинт один, перевод уже есть.
- Fake за флагом `useFakeData` — `TrainerSummariesFakeDataSource`, три вида карточек из
  концепта по порядку тренеров.
- `HomeScreen` (`lib/features/home`) удалён вместе с `trainers_screen_test.dart`
  (2026-12-08, по указанию оркестратора). `TrainersList` и `TrainerCard` в
  `lib/features/workout` больше не используются — зона program.

## S-25 Профиль

- Новый вид только у клиента во вкладке; тренер и администратор (`/account/profile`) —
  прежний `ProfileDetails`.
- Фото — пока инициалы: `avatar_url` в `/auth/me` — BE-4.4, модель профиля — зона auth.
  «Изменить фото» (MOB-4.1) не сделано.
- **Шевронов у строк нет**: пользователь убрал стрелку у «Настроек» (коммит `af3bd5b`,
  тест «у строки «Настройки» нет стрелки»), для единообразия убраны у всех строк, хотя в
  концепте они есть.
- Строка Telegram: «Не привязан» второй строкой и кнопка «Привязать» под подписью, а не
  справа — иначе 320 px с шрифтом ×2 переполняются.
- Строки «Доступ тренеров к Health», «Уведомления», «Apple Health / Health Connect» ведут на
  `/profile/sharing`, `/profile/notifications`, `/profile/health` — заглушки в
  `tab_routes.dart`. Строки Health скрыты флагом `health`.
- Аватар уменьшен до 72 (в концепте 92), кнопки — 56: иначе на 402×874 сообщение об ошибке
  удаления сдвигает «Выйти» и «Удалить аккаунт».

## S-30

- `UpdateRequiredScreen` и `compareVersions`/`isUpdateRequired`
  (`lib/features/app_update`); к конфигу не подключён. Открытие стора — колбэк `onUpdate`
  (подключить через `ExternalLinkLauncher`, адреса сторов ещё нет в конфиге).

## Liquid Glass (из Addicted Gym)

Перенесено (структура и API как в `addicted_gym`, цвета и шрифты — Mentorix):

| Откуда (`addicted_gym`) | Куда | Что изменено |
|---|---|---|
| `core/theme/app_glass_theme.dart` | `lib/core/theme/app_glass_theme.dart` | подложка из `AppLightColors.background`; подключено в `main.dart` (`LiquidGlassWidgets.wrap(theme:)`) |
| `core/widgets/app_dialog.dart` | `lib/core/widgets/app_dialog.dart` | без `AppMotion`: «уменьшение движения» по `MediaQuery` |
| `app_confirm_dialog.dart`, `app_info_dialog.dart` | то же | «Отмена» — `l10n.cancelAction` |
| `app_button.dart` | то же | без спиннера-картинки и `LayoutBuilder` (кнопка стоит в `SliverFillRemaining`) |
| `app_accent_glass_button.dart` | то же | цвет по умолчанию `brand.sky`, текст `brand.skyText`; `IconData` вместо `AppIcon` |
| `app_glass_icon_button.dart` | то же | `IconData` вместо `AppIcon` |
| `app_segmented_control.dart` | то же | токены Mentorix |
| `features/shell/widgets/app_bottom_nav_bar.dart` | подход к подписям | ужимание подписи, хаптик на смену вкладки |
| `core/widgets/app_user_avatar.dart`, `app_menu_item.dart` | `app_user_avatar.dart`, `app_menu_item.dart` + `app_menu_group.dart` | аватар без `cached_network_image` (`Image.network`, инициалы пока грузится); строка без `AppIcon` и `HugeIcons` |
| `features/app_update/…/update_required_view.dart`, `domain/app_version.dart` | `lib/features/app_update` | без заметок к релизу |

Вторым заходом перенесены: `app_text_field.dart` (без встряски `AppShake`),
`app_text_input_dialog.dart`, `app_number_input_dialog.dart` (кнопки — новые общие
строки `saveAction`, `doneAction`), `app_skeleton.dart` (цвет `muted`), 
`app_staggered_entrance.dart` (кривая `easeOutCubic` вместо `AppMotion.settle`), а также
`AppSwitch` (`GlassSwitch` 50×28, как в профиле Addicted Gym) и `AppMenu` (`GlassMenu`,
как меню сортировки рецептов). Отдельных файлов для них в Addicted Gym нет — обёртки
собраны по местам использования. «Уменьшение движения» — `MediaQuery.disableAnimations`.

Не перенесено: `app_large_title_header`, `app_link_tile` (в проекте уже есть
`LargeTitleSliverAppBar` и `AppMenuItem`).

Переведены на стекло: «Выйти», «Удалить аккаунт», диалог удаления аккаунта
(`AppConfirmDialog`), кнопка S-30. Диалог отметки дня (`confirm_completion_dialog.dart`) —
зона program, не тронут.
