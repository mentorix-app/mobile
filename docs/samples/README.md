# Образцы ответов API

Живые ответы клиентского API для проверки моделей и тестов. Секреты и личные данные
заменены до коммита (UUID, имена, почты, ссылки).

| Файл | Запрос |
|---|---|
| `client_trainers.json` | `GET /client/trainers` |
| `client_program.json` | `GET /client/trainers/{trainer_id}/program` |
| `client_analytics_empty.json` | `GET /client/trainers/{trainer_id}/analytics`, **до первой отметки** (пустая статистика) |
| `client_analytics.json` | то же, **после первой отметки** (запись с результатом и, если тренер ответил, с его ответом). Кнопка debug-экрана копирует **настоящий** ответ: `result_text` и текст тренера в нём не замаскированы (маска `***` бывает только в журнале запросов), поэтому перед коммитом личный текст заменяет человек |

## Новые образцы (2026-12-12): ещё не сняты

Кнопки на debug-экране добавлены, файлы нужно снять на устройстве с аккаунтом, у которого
есть отметки: `app_config.json` (`GET /app/config`), `client_completions.json`
(`GET /client/completions`, 30 дней), `client_completion.json` (`GET /client/completions/{id}`),
`client_stickers.json` (`GET /client/stickers`, −30…+30 дней). В `client_trainers.json` и
`client_program.json` теперь есть `program_summary`, `avatar_url`, `completion_id` — снять заново.

## Как снять

1. Запустить debug-сборку: `flutter run --dart-define-from-file=config/stage.json`.
2. Войти аккаунтом, которому назначена программа («Mentorix Mobile Test»).
3. Профиль → иконка «Debug: API samples» (`{ }`, справа в шапке) → нужная кнопка (`GET /client/trainers`,
   `…/program` или `…/analytics`). Тело ответа уходит в буфер обмена.
4. Вставить в файл из таблицы и заменить личное. В статистике личные тексты — `result_text`
   записей и `text` ответов тренера (`comments`), имена тренера и клиента, UUID.

Иконка есть только в debug; в release экрана нет.

## Образец программы v2 (2026-11-08)

`client_program.json` — ответ после переноса раундов и времени на уровень блока; id и
имена заменены заглушками (`00000000-0000-4000-8000-…`, «Test Trainer»), структура не тронута.

- Поля блока — только `snake_case`: `rounds`, `duration_sec`, `time_cap_sec`, `work_sec`,
  `rest_sec`. У `single` все пять приходят `null` (ключи есть); у групп приходят нужные.
- У упражнений групповых блоков ключа `sets` нет совсем; у `single` он есть (`sets: "3"` без
  `reps` у Arnold Press).
- Одна неделя, семь дней: день 1 — single (Back Squat 5×5), суперсет на 4 раунда, single
  (Arnold Press, sets 3); день 2 — EMOM 10 раундов; день 4 — AMRAP 12 мин; день 5 — «На
  время» (3 раунда, лимит 15 мин) и интервалы (8 раундов, работа 40 с, отдых 20 с); дни 3, 6, 7 —
  отдых. Прежний образец (2026-10-20, `sets` у групп, без полей блока) устарел.

## Что показали образцы (2026-10-20)

- Упражнение без группы приходит блоком `block_type: "single"`.
- День отдыха — `"blocks": []`.
- У упражнений AMRAP нет ключа `sets` (не `null`); `reps` — строка (`"8-12"`).
- `instruction` и `preview_image_url` без значения — пустая строка.
- `completed_days` — пустой массив, пока ничего не отмечено.
- `category` и `difficulty` — ключи (`functional`, `intermediate`).

Это тестовый аккаунт и тестовая программа: UUID и имя тренера настоящие, но секретов
в файлах нет.

## Что показал образец статистики до первой отметки (2026-10-22)

`client_analytics_empty.json` сверен с `ClientSelfAnalytics` в `docs/api/openapi.yaml`:
все обязательные поля на месте, лишних нет.

- `recent_completions: []`, `activity.by_program: []`, `first_completed_at` и
  `last_completed_at` — `null`, `week_streak` и счётчики — `0`.
- `current_assignment` есть сразу после назначения: `progress.total_training_days: 3`,
  одна неделя в `progress.weeks`. `assignment_id` в нём нет (он только в ответе программы).
- `completion_percent` приходит **целым** (`0`, а не `0.0`) — модель читает любое число.
- `client.display_name` — пустая строка (имя у аккаунта не задано); `trainer.display_name`
  заполнено. Пустое имя допустимо.
- `expires_at: null`, как и сказано в схеме для этого пути.
- Идентификаторы читаются как строки, формат UUID модели и тесты не проверяют
  (при обезличивании образцов значения могут быть изменены).

## Что показал образец после двух отметок (2026-10-29)

`client_analytics.json` сверен с моделями: правок не потребовалось.

- Две записи в `recent_completions`, новые сверху; у новой (неделя 1, день 2) один
  элемент в `comments`, у старой — пустой массив.
- Время `completed_at` и `created_at` ответа — UTC; приложение показывает его в часовом
  поясе устройства.
- `completion_percent` дробный (`66.7`), приложение показывает `66.7%` / `66,7%`.
- `current_assignment.progress.weeks` — одна неделя, разбивка по неделям не рисуется.
- `is_current_cycle` и `expires_at` в моделях не разбираются (клиенту не нужны).
