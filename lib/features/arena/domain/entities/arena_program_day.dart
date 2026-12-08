/// Где комплекс Арены живёт в программе: тренер, программа и день. По этим данным
/// закрытый рейтинг ведёт в день («Открыть Неделю 2 · День 3», R-1.21).
class ArenaProgramDay {
  const ArenaProgramDay({
    required this.trainerId,
    required this.trainerDisplayName,
    required this.programId,
    required this.programName,
    required this.programNameRu,
    required this.dayKey,
    required this.weekNumber,
    required this.dayNumber,
  });

  final String trainerId;
  final String trainerDisplayName;
  final String programId;
  final String programName;
  final String? programNameRu;
  final String dayKey;

  /// Номер недели и дня с 1; `0` — бэкенд не прислал.
  final int weekNumber;
  final int dayNumber;

  /// Название программы на языке интерфейса: `program_name_ru` для `ru`, если
  /// есть, иначе `program_name`.
  String programNameFor(String languageCode) =>
      languageCode == 'ru' && programNameRu != null
      ? programNameRu!
      : programName;
}
