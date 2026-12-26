import 'package:flutter/widgets.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

/// Блок дня вместе со всем, что нужно таймеру (ветка timer) и вводу результата
/// Арены (ветка arena): кто тренер, какой день и какая версия программы была на
/// экране (`program_version_id` уходит в `PUT …/result`, BE-1.12).
@immutable
class DayBlockRef {
  const DayBlockRef({
    required this.trainerId,
    required this.dayKey,
    required this.weekNumber,
    required this.dayNumber,
    required this.block,
    required this.dayCompleted,
    this.programVersionId,
  });

  final String trainerId;
  final String dayKey;
  final int weekNumber;
  final int dayNumber;
  final ProgramBlock block;

  /// День уже отмечен (S-11 «выполнено»).
  final bool dayCompleted;

  /// Версия назначенной программы; `null`, если назначение пришло без неё.
  final String? programVersionId;
}

typedef DayBlockCallback = void Function(BuildContext context, DayBlockRef ref);

typedef DayBlockWidgetBuilder =
    Widget Function(BuildContext context, DayBlockRef ref);

/// Строитель содержимого выполненного дня по `completion_id` из
/// `completed_days`.
typedef DayCompletionWidgetBuilder =
    Widget Function(BuildContext context, String completionId);

/// Что экран дня (S-11) отдаёт наружу. Подключается в одном месте — в
/// `builder` маршрута дня (`DayScreen(actions: …)`). Колбэк `null` — кнопки нет.
@immutable
class DayScreenActions {
  const DayScreenActions({
    this.onOpenTimer,
    this.onSubmitResult,
    this.arenaStatusBuilder,
    this.arenaActionBuilder,
    this.arenaScopeBuilder,
    this.showArena = true,
    this.completionDetailsBuilder,
  });

  /// «Таймер» у блока (не у заметки, MOB-11.3): открыть S-13.
  final DayBlockCallback? onOpenTimer;

  /// «Внести результат» у комплекса Арены: открыть S-17.
  final DayBlockCallback? onSubmitResult;

  /// Статус комплекса Арены под упражнениями: стек аватаров и «9 из 12
  /// закрыли» или «Твоё место #3 из 10 ›» и «Изменить ⋯» (MOB-1.2). Данные
  /// рейтинга — у фичи Арены; без строителя строки статуса нет.
  final DayBlockWidgetBuilder? arenaStatusBuilder;

  /// Кнопка вместо «Внести результат»: фича Арены знает, внесён ли он уже.
  final DayBlockWidgetBuilder? arenaActionBuilder;

  /// Обёртка карточки комплекса с данными рейтинга: их читают статус и кнопка.
  final Widget Function(BuildContext context, DayBlockRef ref, Widget child)?
  arenaScopeBuilder;

  /// Флаг `arena_enabled` (C-11): выключен — комплекс рисуется обычным блоком.
  final bool showArena;

  /// Текст результата и ответ тренера в карточке «Выполнено» (S-11). В ответе
  /// программы их нет: отметка приходит из `GET /client/completions/{id}`
  /// (BE-10.4, данные — у фичи календаря). Готовый виджет для ответа —
  /// `DayCompletionDetails`. Без строителя карточка показывает только дату.
  final DayCompletionWidgetBuilder? completionDetailsBuilder;
}
