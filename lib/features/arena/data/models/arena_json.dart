import 'package:mentorix_app/core/logging/debug_log.dart';

/// Терпимое чтение JSON Арены (`CLAUDE.md`, раздел 5): неизвестное поле, `null`
/// или значение не того типа не роняют экран. Исключение бросается только для
/// идентификатора, без которого объект бессмыслен.
abstract final class ArenaJson {
  static const _tag = 'mentorix.arena';

  /// Обязательный непустой идентификатор, иначе [FormatException].
  static String id(Map<String, dynamic> json, String key) {
    final value = optionalString(json, key);
    if (value == null) throw FormatException('$key is missing');
    return value;
  }

  static String? optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String string(Map<String, dynamic> json, String key) =>
      optionalString(json, key) ?? '';

  /// Целое: `int` или дробное (обрезается); строка с числом тоже принимается.
  static int? optionalInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    final number = switch (value) {
      num() => value,
      String() => num.tryParse(value.trim()),
      _ => null,
    };
    if (number == null || !number.isFinite) return null;
    return number.toInt();
  }

  static int integer(Map<String, dynamic> json, String key) =>
      optionalInt(json, key) ?? 0;

  /// Дробное (`load_kg` приходит как `102.5` или строкой `"102.50"` из numeric).
  static double? optionalDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    final number = switch (value) {
      num() => value.toDouble(),
      String() => double.tryParse(value.trim()),
      _ => null,
    };
    return number != null && number.isFinite ? number : null;
  }

  static bool boolean(Map<String, dynamic> json, String key) =>
      json[key] == true;

  static DateTime? dateTime(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is String ? DateTime.tryParse(value)?.toUtc() : null;
  }

  static Map<String, dynamic>? object(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is Map<String, dynamic> ? value : null;
  }

  /// Список объектов; не-объекты пропускаются с записью в debug-лог.
  static List<Map<String, dynamic>> objects(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value is! List) return const [];
    final result = <Map<String, dynamic>>[];
    var skipped = 0;
    for (final item in value) {
      if (item is Map<String, dynamic>) {
        result.add(item);
      } else {
        skipped++;
      }
    }
    if (skipped > 0) skip(key, '$skipped item(s) are not objects');
    return result;
  }

  /// Разбор списка, где плохой элемент пропускается, а не роняет весь ответ.
  static List<T> each<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) parse,
  ) {
    final result = <T>[];
    for (final item in objects(json, key)) {
      try {
        result.add(parse(item));
      } on FormatException catch (e) {
        skip(key, e.message);
      }
    }
    return result;
  }

  /// Содержимое элемента не пишется: в нём имена людей.
  static void skip(String where, String reason) =>
      DebugLog.write(_tag, 'skipped $where: $reason');
}
