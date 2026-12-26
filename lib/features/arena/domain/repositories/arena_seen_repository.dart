import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';

/// Последнее увиденное место и число 🔥 по каждой Арене (D-22). Источник дельты
/// на табло (S-15), бейджа вкладки (MOB-3.6) и блока «Арена · с прошлого раза»
/// на «Сегодня».
abstract interface class ArenaSeenRepository {
  /// `leaderboard_id`, у которого посмотрели рейтинг, внесли или удалили
  /// результат: табло, бейдж, «Сегодня» и день перечитывают данные.
  Stream<String> get changes;

  Map<String, ArenaSeen> readAll();

  ArenaSeen? read(String leaderboardId);

  Future<void> markSeen(
    String leaderboardId, {
    required int? rank,
    required int reactions,
  });

  /// Свой результат удалён: сравнивать больше не с чем.
  Future<void> forget(String leaderboardId);
}
