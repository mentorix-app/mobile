import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';

enum StickerEditorStatus { editing, saving, saved, deleted }

/// Редактор стикера S-22. Текст живёт в `TextEditingController` листа, здесь —
/// эмодзи, цвет и ход сохранения.
class StickerEditorState extends Equatable {
  const StickerEditorState({
    required this.date,
    this.existing,
    this.icon = StickerIcon.fallback,
    this.color = StickerColor.fallback,
    this.status = StickerEditorStatus.editing,
    this.failure,
  });

  final DateTime date;

  /// Стикер, который редактируем; `null` — новый («Отклеить» нет).
  final DaySticker? existing;
  final StickerIcon icon;
  final StickerColor color;
  final StickerEditorStatus status;

  /// Последняя ошибка сохранения или удаления — для уведомления.
  final StickerFailure? failure;

  bool get isBusy => status == StickerEditorStatus.saving;

  StickerEditorState copyWith({
    StickerIcon? icon,
    StickerColor? color,
    StickerEditorStatus? status,
    StickerFailure? failure,
  }) => StickerEditorState(
    date: date,
    existing: existing,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [date, existing, icon, color, status, failure];
}
