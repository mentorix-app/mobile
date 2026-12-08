import 'package:equatable/equatable.dart';

/// Ответ тренера на отметку (`trainer_comment`).
class CompletionReply extends Equatable {
  const CompletionReply({required this.text, this.createdAt});

  final String text;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [text, createdAt];
}

/// Мой результат Арены для комплекса из отмеченного дня (`leaderboard_results[]`).
/// Счёт (`score`) не разбирается здесь: его формат зависит от `score_type`, а
/// показ результата — зона Арены.
class CompletionArenaResult extends Equatable {
  const CompletionArenaResult({
    required this.leaderboardId,
    required this.title,
    this.scoreType = '',
    this.rank,
    this.participantsCount,
    this.submittedAt,
  });

  final String leaderboardId;
  final String title;
  final String scoreType;
  final int? rank;
  final int? participantsCount;
  final DateTime? submittedAt;

  @override
  List<Object?> get props => [
    leaderboardId,
    title,
    scoreType,
    rank,
    participantsCount,
    submittedAt,
  ];
}

/// Отметка дня по любому тренеру (`GET /client/completions`, BE-10.1). Данные
/// дня — из сохранённой отметки, а не из текущей программы.
class DayCompletion extends Equatable {
  const DayCompletion({
    required this.completionId,
    required this.completedAt,
    this.trainerId = '',
    this.trainerDisplayName = '',
    this.programId = '',
    this.programName = '',
    this.programNameRu = '',
    this.weekNumber = 0,
    this.dayNumber = 0,
    this.dayKey = '',
    this.resultText = '',
    this.trainerComment,
    this.isCurrentCycle = false,
    this.arenaResults = const [],
  });

  final String completionId;

  /// Момент в UTC; день календаря считает клиент по своему поясу (R-10.2).
  final DateTime completedAt;
  final String trainerId;
  final String trainerDisplayName;
  final String programId;
  final String programName;
  final String programNameRu;
  final int weekNumber;
  final int dayNumber;
  final String dayKey;
  final String resultText;

  /// `null` — тренер ещё не ответил (жёлтая точка, R-10.4).
  final CompletionReply? trainerComment;

  /// Отметка текущего назначения, её день есть в текущей версии: можно открыть
  /// день программы (MOB-10.4).
  final bool isCurrentCycle;
  final List<CompletionArenaResult> arenaResults;

  bool get awaitsReply => trainerComment == null;

  bool get canOpenDay =>
      isCurrentCycle && trainerId.isNotEmpty && dayKey.isNotEmpty;

  @override
  List<Object?> get props => [
    completionId,
    completedAt,
    trainerId,
    trainerDisplayName,
    programId,
    programName,
    programNameRu,
    weekNumber,
    dayNumber,
    dayKey,
    resultText,
    trainerComment,
    isCurrentCycle,
    arenaResults,
  ];
}
