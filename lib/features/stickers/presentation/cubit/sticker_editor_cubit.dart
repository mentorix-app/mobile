import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';
import 'package:mentorix_app/features/stickers/domain/sticker_rules.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_state.dart';

/// Редактор стикера S-22 (MOB-6.5, MOB-6.6). Сохранение оптимистичное — это
/// делает репозиторий; при ошибке лист остаётся открытым с текстом.
class StickerEditorCubit extends Cubit<StickerEditorState> {
  StickerEditorCubit({
    required StickersRepository repository,
    required DateTime date,
    DaySticker? existing,
  }) : _repository = repository,
       super(
         StickerEditorState(
           date: CalendarDate.dateOnly(date),
           existing: existing,
           icon: existing?.icon ?? StickerIcon.fallback,
           color: existing?.color ?? StickerColor.fallback,
         ),
       );

  final StickersRepository _repository;

  void selectIcon(StickerIcon icon) => emit(state.copyWith(icon: icon));

  void selectColor(StickerColor color) => emit(state.copyWith(color: color));

  Future<void> save(String text) async {
    final normalized = StickerRules.normalize(text);
    if (state.isBusy || !StickerRules.isValidText(normalized)) return;

    emit(state.copyWith(status: StickerEditorStatus.saving));
    try {
      await _repository.save(
        DaySticker(
          date: state.date,
          icon: state.icon,
          color: state.color,
          text: normalized,
        ),
        previous: state.existing,
      );
      if (isClosed) return;
      emit(state.copyWith(status: StickerEditorStatus.saved));
    } on StickerFailure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: StickerEditorStatus.editing, failure: failure));
    }
  }

  /// «Отклеить» — только у существующего, после подтверждения в листе.
  Future<void> delete() async {
    if (state.isBusy || state.existing == null) return;

    emit(state.copyWith(status: StickerEditorStatus.saving));
    try {
      await _repository.delete(state.date, previous: state.existing);
      if (isClosed) return;
      emit(state.copyWith(status: StickerEditorStatus.deleted));
    } on StickerFailure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: StickerEditorStatus.editing, failure: failure));
    }
  }
}
