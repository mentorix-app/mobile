import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';

/// Лист дня S-32: мой стикер и отметки дня.
class DaySheetState extends Equatable {
  const DaySheetState({
    this.date,
    this.status = LoadStatus.loading,
    this.failure,
    this.completions = const [],
    this.stickerStatus = LoadStatus.loading,
    this.sticker,
  });

  /// `null`, пока лист из push ещё не узнал дату отметки.
  final DateTime? date;
  final LoadStatus status;
  final CompletionsFailure? failure;
  final List<DayCompletion> completions;
  final LoadStatus stickerStatus;
  final DaySticker? sticker;

  DaySheetState copyWith({
    DateTime? date,
    LoadStatus? status,
    CompletionsFailure? failure,
    List<DayCompletion>? completions,
    LoadStatus? stickerStatus,
    DaySticker? sticker,
    bool clearSticker = false,
  }) => DaySheetState(
    date: date ?? this.date,
    status: status ?? this.status,
    failure: failure,
    completions: completions ?? this.completions,
    stickerStatus: stickerStatus ?? this.stickerStatus,
    sticker: clearSticker ? null : sticker ?? this.sticker,
  );

  @override
  List<Object?> get props => [
    date,
    status,
    failure,
    completions,
    stickerStatus,
    sticker,
  ];
}
