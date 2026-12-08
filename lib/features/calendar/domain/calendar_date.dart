/// Даты календаря пользователя (C-02, R-10.2): день считается по часовому поясу
/// устройства, а стикеры привязаны к дате `YYYY-MM-DD` без времени.
///
/// Дни сдвигаются конструктором `DateTime(y, m, d + n)`, а не `add(Duration)`:
/// так переход на летнее время не уводит дату на соседний день.
abstract final class CalendarDate {
  /// Полночь того же дня в местном времени.
  static DateTime dateOnly(DateTime value) {
    final local = value.isUtc ? value.toLocal() : value;
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Понедельник недели, в которой лежит [date].
  static DateTime weekStart(DateTime date) {
    final day = dateOnly(date);
    return addDays(day, -(day.weekday - DateTime.monday));
  }

  /// Первое число месяца.
  static DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

  static DateTime addMonths(DateTime month, int months) =>
      DateTime(month.year, month.month + months);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// `YYYY-MM-DD`.
  static String key(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Строгий разбор `YYYY-MM-DD`; мусор и несуществующая дата (`2026-02-30`) —
  /// `null`.
  static DateTime? parse(String? value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }
}
