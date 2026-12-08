import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';

/// Состояние клетки карты программы (R-10.5).
enum ProgramMapCellKind {
  /// Отмечен: lime, дата отметки, если сервер её прислал.
  done,

  /// Следующая тренировка (R-10.6): синяя рамка.
  next,

  /// Тренировочный день впереди: «Д3».
  todo,

  /// День отдыха (D-31): пунктир; 📝, если в нём заметка тренера.
  rest,

  /// Дня с таким номером в неделе нет: пустое место.
  empty,
}

class ProgramMapCell extends Equatable {
  const ProgramMapCell({
    required this.kind,
    required this.weekNumber,
    required this.dayNumber,
    this.day,
    this.completedAt,
  });

  final ProgramMapCellKind kind;
  final int weekNumber;
  final int dayNumber;

  /// `null` у [ProgramMapCellKind.empty].
  final ProgramDay? day;
  final DateTime? completedAt;

  bool get hasArena => day?.hasLeaderboard ?? false;
  bool get hasNote => day?.hasTrainerNote ?? false;

  /// Открывается ли день по тапу: нужен ключ; отдых — только с заметкой.
  bool get canOpen {
    final day = this.day;
    if (day == null || day.dayKey.isEmpty) return false;
    return kind != ProgramMapCellKind.rest || day.hasTrainerNote;
  }

  @override
  List<Object?> get props => [kind, weekNumber, dayNumber, day, completedAt];
}

class ProgramMapRow extends Equatable {
  const ProgramMapRow({required this.weekNumber, required this.cells});

  final int weekNumber;
  final List<ProgramMapCell> cells;

  @override
  List<Object?> get props => [weekNumber, cells];
}

/// Карта программы S-10: строка — неделя, колонка — `day_number` (до 7).
///
/// Длинная программа (больше [windowSize] недель) в свёрнутом виде показывает
/// текущую неделю ± 2 и «ещё N недель» (MOB-10.2). Текущая неделя — неделя
/// следующей тренировки; всё выполнено — последняя.
class ProgramMap extends Equatable {
  const ProgramMap({
    required this.columns,
    required this.rows,
    required this.currentWeek,
  });

  static const windowSize = 5;
  static const maxColumns = 7;

  final int columns;
  final List<ProgramMapRow> rows;

  /// `null` — недель нет.
  final int? currentWeek;

  factory ProgramMap.of(TrainerProgram data) {
    final next = const FindNextWorkoutDay()(data);
    final weeks = data.weeks;

    var columns = 1;
    for (final week in weeks) {
      for (final day in week.days) {
        if (day.dayNumber > columns) columns = day.dayNumber;
      }
    }
    if (columns > maxColumns) columns = maxColumns;

    ProgramMapCell cell(int weekNumber, int dayNumber, ProgramDay? day) {
      if (day == null) {
        return ProgramMapCell(
          kind: ProgramMapCellKind.empty,
          weekNumber: weekNumber,
          dayNumber: dayNumber,
        );
      }
      final kind = day.isRest
          ? ProgramMapCellKind.rest
          : data.isCompleted(day)
          ? ProgramMapCellKind.done
          : next != null && identical(next.day, day)
          ? ProgramMapCellKind.next
          : ProgramMapCellKind.todo;
      return ProgramMapCell(
        kind: kind,
        weekNumber: weekNumber,
        dayNumber: dayNumber,
        day: day,
        completedAt: kind == ProgramMapCellKind.done ? data.completedAtFor(day) : null,
      );
    }

    final rows = [
      for (final week in weeks)
        ProgramMapRow(
          weekNumber: week.weekNumber,
          cells: [
            for (var n = 1; n <= columns; n++)
              cell(
                week.weekNumber,
                n,
                week.days.where((d) => d.dayNumber == n).firstOrNull,
              ),
          ],
        ),
    ];

    final current =
        next?.weekNumber ??
        (weeks.isEmpty
            ? null
            : data.isFinished
            ? weeks.last.weekNumber
            : weeks.first.weekNumber);

    return ProgramMap(columns: columns, rows: rows, currentWeek: current);
  }

  /// Нужна ли кнопка «ещё N недель».
  bool get isLong => rows.length > windowSize;

  /// Строки свёрнутой карты: текущая ± 2, у краёв окно сдвигается, чтобы недель
  /// было [windowSize].
  List<ProgramMapRow> visibleRows({required bool expanded}) {
    if (expanded || !isLong) return rows;

    final index = rows.indexWhere((r) => r.weekNumber == currentWeek);
    final center = index < 0 ? 0 : index;
    final start = (center - 2).clamp(0, rows.length - windowSize);
    return rows.sublist(start, start + windowSize);
  }

  /// Сколько недель скрыто в свёрнутой карте.
  int get hiddenCount => isLong ? rows.length - windowSize : 0;

  @override
  List<Object?> get props => [columns, rows, currentWeek];
}
