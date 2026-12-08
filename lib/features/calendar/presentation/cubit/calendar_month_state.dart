import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';

/// Календарь месяца S-19: отметки и стикеры грузятся независимо.
class CalendarMonthState extends Equatable {
  const CalendarMonthState({
    required this.month,
    required this.today,
    this.status = LoadStatus.loading,
    this.failure,
    this.completionsByDay = const {},
    this.stickers = const {},
    this.selectedDay,
  });

  /// Первое число показанного месяца.
  final DateTime month;
  final DateTime today;
  final LoadStatus status;
  final CompletionsFailure? failure;
  final Map<DateTime, List<DayCompletion>> completionsByDay;
  final Map<DateTime, DaySticker> stickers;

  /// День, чьё содержимое показано под календарём.
  final DateTime? selectedDay;

  /// Вперёд дальше текущего месяца не листаем: там нет отметок. Стикеры на
  /// будущее клеятся с полосы недели и из листа дня.
  bool get canGoNext => month.isBefore(DateTime(today.year, today.month));

  List<DayCompletion> completionsOn(DateTime day) =>
      completionsByDay[day] ?? const [];

  CalendarMonthState copyWith({
    DateTime? month,
    DateTime? today,
    LoadStatus? status,
    CompletionsFailure? failure,
    Map<DateTime, List<DayCompletion>>? completionsByDay,
    Map<DateTime, DaySticker>? stickers,
    DateTime? selectedDay,
    bool clearSelection = false,
  }) => CalendarMonthState(
    month: month ?? this.month,
    today: today ?? this.today,
    status: status ?? this.status,
    failure: failure,
    completionsByDay: completionsByDay ?? this.completionsByDay,
    stickers: stickers ?? this.stickers,
    selectedDay: clearSelection ? null : selectedDay ?? this.selectedDay,
  );

  @override
  List<Object?> get props => [
    month,
    today,
    status,
    failure,
    completionsByDay,
    stickers,
    selectedDay,
  ];
}
