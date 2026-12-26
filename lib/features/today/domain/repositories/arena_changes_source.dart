import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';

/// «Арена · с прошлого раза». Данные и дельту (D-22) считает фича Арены; здесь —
/// только интерфейс, адаптер подключается после слияния (decisions-today.md).
/// Бросает только `TodayFailure`.
abstract class ArenaChangesSource {
  /// Пустой список — блок скрыт.
  Future<List<ArenaChange>> load();

  /// Посмотрели рейтинг или изменили результат — пора перечитать.
  Stream<Object?> get changes;
}
