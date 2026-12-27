# Арена (F1, мобилка) — решения агента arena

Ветка `feat/v1-arena`. Зона: `lib/features/arena/`, `test/features/arena/`, блок
`arena…` в ARB. Решения, которые спека не задаёт однозначно или которые нужно
доделать при слиянии.

## Перенос при слиянии (TODO)

| Что | Где сейчас | Куда |
|---|---|---|
| Цвета бренда `brand-*`, `medal-*`, `arena-gradient` (значения строго из спеки, раздел 5) | `presentation/theme/arena_palette.dart` | токены темы `context.themeExt` (MOB-DS.1, агент shell); файл удалить — сделано (I-11) |
| Пути API | `data/arena_endpoints.dart` (`ArenaEndpoints`) | `ApiEndpoints` — перенесено (I-12) |
| Коды ошибок `leaderboard_not_found`, `invalid_score`, `leaderboard_locked`, `cannot_react_own_result` | `data/arena_error_codes.dart` | `ApiErrorCodes`. `program_changed`, `rate_limited` и коды токенов уже берутся из `ApiErrorCodes` |
| Ключ `arena_last_seen_v1` (последнее увиденное место, D-22) | `data/storage/arena_storage_keys.dart` | `StorageKeys` |
| Регистрация DI | `arena_feature.dart` → `registerArenaFeature(getIt)` | вызвать из `configureDependencies()` после `SharedPreferences` и `Dio` (`DioNames.api`) |
| Кнопка на стекле | `widgets/arena_action_button.dart` (`GlassButton.custom`) | общий `AppButton` (переносит shell) |
| Анимации | `arena_motion.dart`, `arena_rolling_number.dart`, `arena_shake.dart` | `arena_motion.dart` заменён общим `AppMotion` (2026-12-27); остальные — в фиче |
| Лист действий строки | `widgets/arena_entry_actions.dart` | заменён общим `AppActionSheet`, файл удалён (2026-12-27) |

`ApiEndpoints`, `ApiErrorCodes`, `StorageKeys`, `service_locator.dart` не правились,
чтобы не конфликтовать с параллельными ветками.

## Liquid Glass и Addicted Gym

> С 2026-12-27 стекла на экранах Арены нет: решение пользователя, см. I-17 в
> `decisions-integration.md`. Ниже — как было сделано в v1.0.

- Кнопки, сегменты, степперы, диалог — `liquid_glass_widgets` напрямую:
  `GlassButton.custom` (главная кнопка с заливкой `arena-gradient`), `GlassIconButton`
  (− / + степпера), `GlassSegmentedControl` (фильтр табло по программе; «Уложился /
  Не уложился в кэп»), `GlassDialog` + `GlassDialogAction` (удаление результата),
  `GlassBackdropGroup` (степпер). Своих обёрток с именами `AppButton` и т. п. нет.
- Из Addicted Gym (только чтение) перенесены подходы: `AppRollingNumber` →
  `ArenaRollingNumber` (место на S-18), `AppShake` → `ArenaShake` (ошибка ввода
  S-17), `AppMotion` → `ArenaMotion` (длительности, «Уменьшить движение»),
  `GramsStepper` → `ArenaNumberStepper` (стекло «− число +», число можно набрать),
  `FriendActionSheet` → `ArenaEntryActions` (системный лист на iOS, нижний на
  Android), `AppConfirmDialog` → `GlassDialog` в листе S-17. Цвета и шрифты —
  только тема Mentorix.

## Данные

- **Источник — флаг** `ArenaConfig.useFake`. По умолчанию `false` — настоящий API
  (с 2026-12-26); фейк — `--dart-define=ARENA_FAKE=true`.
- `FakeArenaDataSource` — данные концепта (Гребля 2 км #5 из 9, Fran закрыт 9 из 12,
  Cindy 18+7 #2 из 8, Murph #1 из 4, Grace — снят тренером, 1ПМ приседа — пустой).
  Считает места как сервер (`rank_value`, `RANK()`, при равенстве выше внёсший
  раньше), проверяет тем же валидатором, отвечает теми же ошибками.
- Неизвестный `score_type` — элемент списка пропускается (показать нечем), рейтинг
  целиком — «неизвестная ошибка». Неизвестный `my_status` — «не внесён».
- `PUT …/result`: ответ — рейтинг, `previous_rank` ждём **на верхнем уровне** ответа
  — сверено с бэкендом, так и есть.
- Тело `PUT` — только поля типа + `note` + `program_version_id` (если передан).
- Длина заметки в контракте не задана — лимит 1000, как у текста отметки дня.
- Фильтр табло по программе — на клиенте (чипы строятся по всем Аренам), а не
  `?program_id=`: переключение не ходит в сеть.

## D-22: дельта места

- Хранится `{leaderboard_id: {rank, reactions}}` в `shared_preferences`.
- «Увидел» = открыл открытый рейтинг S-16 или отправил результат (S-17). Просмотр
  табло дельту не гасит: иначе «↓1 обогнали» мелькнёт один раз и пропадёт.
- Нет сохранённого — изменений нет (первый просмотр ничего не сообщает).
- Сверху табло — карточки с изменением, дальше порядок сервера.
- `ArenaListState.hasNews` — для бейджа вкладки (MOB-3.6); `ArenaSeenRepository` —
  для блока «Арена · с прошлого раза» на «Сегодня».

## Экраны

- Навигация отдаётся колбэками (`onOpenLeaderboard`, `onOpenDay`, …): роутер правит
  только shell.
- «Нет тренера» на S-15 — параметр `hasTrainer` (знает оболочка по `TrainersCubit`).
- S-16: своя строка закрепляется внизу, когда её `RenderBox` вне области прокрутки.
  Закрытый и пустой рейтинг — один вид (`LeaderboardLockedView`), размытый «подиум»
  — заглушки (R-1.11). 🔥 — оптимистично, при ошибке откат и уведомление.
- Жалоба — только причина, без комментария (поле `comment` в API необязательное).
- S-17: сначала таймер, потом свой результат как предзаполнение. «Не уложился в кэп»
  — только при кэпе. Колесо минут — до кэпа, без кэпа — до 1440. `program_changed`
  закрывает лист с `ArenaResultProgramChanged(score, note)`: день перечитывает
  программу и открывает лист снова с этим значением.
- S-18: «до N-го места» — разница для времени (`−0:41`), повторов, кг, м, ккал; для
  раундов+повторов и CAP против финиша — показываем результат того места. «Лучше
  X% атлетов» = `(всего − место) / всего`. Свой результат, разрыв и лидер — в одной карточке.
- S-31 (MOB-3.2): карточка «Сообщить, если тебя обгонят?» внизу S-18. iOS — пока система
  ещё не спрашивала разрешение (`PushPermissionPrompt.canAsk`), Android — пока не привязан
  Telegram. Кнопки «Позже» нет: карточка не перекрывает экран. На iOS после отказа она не
  возвращается, поэтому срок в 14 дней отдельно не хранится. Роутер решает, что предложить,
  Арена знает только `ArenaNotifyOffer`.
- Топ-3 на табло: на узком экране сокращается имя, результат виден всегда.
- Аватары — фото по `avatar_url`, без него — инициалы.
