import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';

/// Изменение стикера на дату: новый вид или `null` — стикера нет. Репозиторий
/// шлёт его сразу (оптимистично) и ещё раз при откате (MOB-6.6).
class StickerChange extends Equatable {
  const StickerChange({required this.date, this.sticker});

  final DateTime date;
  final DaySticker? sticker;

  @override
  List<Object?> get props => [date, sticker];
}
