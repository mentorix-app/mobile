# Mentorix — найденные проблемы

Каждая находка пользователя записывается сюда **до** исправления и параллельно попадает
в этап в `ROADMAP.md`.

Формат пункта:

```
### N. Короткое название
- **Severity:** блокирующая | высокая | средняя | низкая
- **Статус:** ⬜ открыто | 🟡 в работе | ✅ ИСПРАВЛЕНО <дата>
- **Запрошено пользователем:** <дата>
- **Описание:** что видно и как воспроизвести.
- **Что сделано:** (после исправления) файлы и строки.
```

## Журнал исправлений

| Дата | № | Что |
|---|---|---|
| 2026-10-11 | 1 | Тема переключается через `ThemeCubit`, выбор хранится в `shared_preferences` |
| 2026-10-11 | 2 | Пути к картинкам берутся из `Assets` (`lib/generated/assets.dart`) |
| 2026-11-08 | 4 | Раунды и время блока показываются в шапке карточки; поля подтверждены живым ответом |

## Исправлено

### 1. Тема не переключается через Cubit
- **Severity:** средняя
- **Статус:** ✅ ИСПРАВЛЕНО 2026-10-11
- **Запрошено пользователем:** 2026-10-11
- **Описание:** `MentorixApp` держал `themeMode: ThemeMode.system`, выбрать тему внутри
  приложения было нельзя.
- **Что сделано:**
  - `lib/features/theme/` — `ThemeRepository` (domain), `ThemeRepositoryImpl` на
    `shared_preferences` (data), `ThemeCubit` и временная `ThemeModeButton` (presentation);
  - `lib/app.dart` — `themeMode` берётся из `ThemeCubit` через `BlocBuilder`;
  - `lib/main.dart` — `ThemeCubit` в `MultiBlocProvider`, `main()` стал `async`;
  - `lib/core/di/service_locator.dart` — регистрация `SharedPreferences`, репозитория
    и кубита, `configureDependencies()` стал `async`;
  - `lib/features/home/presentation/screens/home_screen.dart` — кнопка в `AppBar`;
  - `lib/l10n/app_en.arb`, `app_ru.arb` — `themeModeSystem`, `themeModeLight`,
    `themeModeDark`.
  - Тесты: `test/features/theme/theme_cubit_test.dart`, `test/widget_test.dart`.

### 2. Пути к картинкам — строковые литералы
- **Severity:** низкая
- **Статус:** ✅ ИСПРАВЛЕНО 2026-10-11
- **Запрошено пользователем:** 2026-10-11
- **Описание:** `HomeScreen` писал `'assets/icons/full-logo.svg'` руками; опечатка
  в пути вылезла бы только в рантайме.
- **Что сделано:** `lib/features/home/presentation/screens/home_screen.dart` использует
  `Assets.iconsFullLogo` и `Assets.iconsFullLogoDark` из `lib/generated/assets.dart`
  (создан расширением VS Code «Flutter Assets Generator Pro»). Файл **хранится в git**:
  расширение работает только в IDE, на чистом клоне и в CI без него файла не будет
  и проект не соберётся.

### 4. В тренировке не отображается количество раундов
- **Severity:** высокая
- **Статус:** ✅ ИСПРАВЛЕНО 2026-11-08 (имена полей подтверждены живым ответом)
- **Запрошено пользователем:** 2026-11-08 (баг тестеров)
- **Описание:** бэкенд и дашборд перенесли раунды и время на уровень блока (`rounds`,
  `duration_sec`, `time_cap_sec`, `work_sec`, `rest_sec`), а `sets` у упражнений групповых
  блоков убрали. Приложение их не читало и подписывало `sets` как «Раунды» только в EMOM.
- **Что сделано:** `ProgramBlock` и `ProgramBlockModel` читают 5 полей
  (`JsonReading.positiveInt`: число любого вида → int, ноль и мусор → `null`; `snake_case`
  приоритетно, `camelCase` запасным); шапка `BlockHeader` + `block_params.dart` («Суперсет · 4
  раунда» и т. д.); `exerciseVolume` в блоке с параметрами показывает только повторы,
  в старом формате — как раньше; 7 строк в оба ARB. Тесты: `json_reading_test`,
  `program_model_test`, `block_params_test`, `exercise_volume_test`, `day_screen_test`
  (по типам, старый и новый формат, 320 px × шрифт ×2). 1125 тестов.
- **Подтверждено живым ответом v2 (2026-11-08):** поля блока только в `snake_case`
  (`rounds`, `duration_sec`, `time_cap_sec`, `work_sec`, `rest_sec`), у `single` все пять
  приходят `null` (ключи есть), у упражнений групповых блоков ключа `sets` нет совсем, у
  `single` он есть. Запасное чтение `camelCase` убрано; образец
  `docs/samples/client_program.json` заменён, тест на образец обновлён.

## Открытые

Пока пусто.

## Снятые

### 3. Пункт из оборвавшегося сообщения
- **Запрошено пользователем:** 2026-10-11
- **Статус:** снят пользователем в тот же день («про 3 пункт забудь»).
