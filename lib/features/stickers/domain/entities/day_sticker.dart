import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';

/// Стикер на дату календаря (F6). Видит только атлет.
class DaySticker extends Equatable {
  const DaySticker({
    required this.date,
    required this.icon,
    required this.color,
    required this.text,
    this.modifiedAt,
  });

  /// Местная полночь даты (`YYYY-MM-DD`, R-6.1): смена часового пояса стикер не
  /// двигает.
  final DateTime date;
  final StickerIcon icon;
  final StickerColor color;
  final String text;
  final DateTime? modifiedAt;

  @override
  List<Object?> get props => [date, icon, color, text, modifiedAt];
}
