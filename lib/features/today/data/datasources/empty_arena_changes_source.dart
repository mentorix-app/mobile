import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/domain/repositories/arena_changes_source.dart';

/// Заглушка до слияния с фичей Арены: изменений нет, блок скрыт.
class EmptyArenaChangesSource implements ArenaChangesSource {
  const EmptyArenaChangesSource();

  @override
  Future<List<ArenaChange>> load() async => const [];
}
