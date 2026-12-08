import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';

/// Что известно о программе тренера для карточки S-09.
enum ProgramSummaryStatus {
  /// Сводка есть ([TrainerSummary.program]).
  available,

  /// Тренер программу не назначил (`program_summary: null`).
  noProgram,

  /// Сводку получить не удалось (старый бэкенд, ошибка): карточка без прогресса.
  unknown,
}

/// Дополнение к тренеру из `GET /client/trainers` (BE-0.4): аватар и сводка
/// программы. Имя и сам список — в `TrainersCubit` (общий с «Прогрессом»).
class TrainerSummary extends Equatable {
  const TrainerSummary({
    required this.trainerId,
    this.avatarUrl,
    this.status = ProgramSummaryStatus.unknown,
    this.program,
  });

  final String trainerId;

  /// `null` — фото нет, рисуются инициалы (C-05).
  final String? avatarUrl;
  final ProgramSummaryStatus status;

  /// Есть только при [ProgramSummaryStatus.available].
  final ProgramSummary? program;

  @override
  List<Object?> get props => [trainerId, avatarUrl, status, program];
}
