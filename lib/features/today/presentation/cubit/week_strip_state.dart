import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';

/// Полоса недели S-08 (MOB-10.1) и «Мой стикер · сегодня» (MOB-6.3).
///
/// Отметки и стикеры копятся по всем показанным неделям: при свайпе назад
/// соседняя неделя уже с точками, а стикер на сегодня виден, на какой бы неделе
/// полоса ни стояла.
class WeekStripState extends Equatable {
  const WeekStripState({
    required this.today,
    required this.weekStart,
    this.status = LoadStatus.loading,
    this.completionsByDay = const {},
    this.stickersStatus = LoadStatus.loading,
    this.stickers = const {},
  });

  final DateTime today;

  /// Понедельник показанной недели.
  final DateTime weekStart;

  /// Отметки показанной недели.
  final LoadStatus status;
  final Map<DateTime, List<DayCompletion>> completionsByDay;
  final LoadStatus stickersStatus;
  final Map<DateTime, DaySticker> stickers;

  DateTime get currentWeekStart => CalendarDate.weekStart(today);

  bool get isCurrentWeek => weekStart == currentWeekStart;

  List<DateTime> get days => [
    for (var i = 0; i < 7; i++) CalendarDate.addDays(weekStart, i),
  ];

  /// «N тренировок на неделе».
  int get weekCompletions => days.fold(
    0,
    (sum, day) => sum + (completionsByDay[day]?.length ?? 0),
  );

  DaySticker? get todaySticker => stickers[today];

  WeekStripState copyWith({
    DateTime? today,
    DateTime? weekStart,
    LoadStatus? status,
    Map<DateTime, List<DayCompletion>>? completionsByDay,
    LoadStatus? stickersStatus,
    Map<DateTime, DaySticker>? stickers,
  }) => WeekStripState(
    today: today ?? this.today,
    weekStart: weekStart ?? this.weekStart,
    status: status ?? this.status,
    completionsByDay: completionsByDay ?? this.completionsByDay,
    stickersStatus: stickersStatus ?? this.stickersStatus,
    stickers: stickers ?? this.stickers,
  );

  @override
  List<Object?> get props => [
    today,
    weekStart,
    status,
    completionsByDay,
    stickersStatus,
    stickers,
  ];
}
