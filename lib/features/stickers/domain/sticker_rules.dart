import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';

/// Правила стикера R-6.2 и R-6.3 — те же, что проверяет бэкенд.
abstract final class StickerRules {
  static const maxLength = 200;

  /// С этого числа символов счётчик желтеет (MOB-6.5).
  static const warnLength = 180;

  /// Дальше этого числа дней вперёд клеить нельзя.
  static const maxDaysAhead = 366;

  /// Длина в кодовых точках Unicode (`runes`), как `char_length` в Postgres.
  static int length(String text) => text.runes.length;

  static String normalize(String text) => text.trim();

  static bool isValidText(String text) {
    final length = StickerRules.length(normalize(text));
    return length >= 1 && length <= maxLength;
  }

  static bool isAllowedDate(DateTime date, {required DateTime today}) =>
      !CalendarDate.dateOnly(date).isAfter(
        CalendarDate.addDays(CalendarDate.dateOnly(today), maxDaysAhead),
      );
}
