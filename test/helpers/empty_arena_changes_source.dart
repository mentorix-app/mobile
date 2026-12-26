import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/domain/repositories/arena_changes_source.dart';

class EmptyArenaChangesSource implements ArenaChangesSource {
  const EmptyArenaChangesSource();

  @override
  Stream<Object?> get changes => const Stream.empty();

  @override
  Future<List<ArenaChange>> load() async => const [];
}
