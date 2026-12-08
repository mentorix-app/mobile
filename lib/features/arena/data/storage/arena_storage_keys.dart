/// Ключи `shared_preferences` Арены.
///
/// TODO(arena): перенести в `StorageKeys` (`lib/core/storage/storage_keys.dart`)
/// при слиянии веток v1 (`docs/spec/decisions-arena.md`).
abstract final class ArenaStorageKeys {
  /// `shared_preferences`, JSON `{leaderboard_id: {"rank": 5, "reactions": 3}}`:
  /// последнее увиденное место и 🔥 (D-22). Не секрет — в secure storage ему
  /// не место.
  static const lastSeen = 'arena_last_seen_v1';
}
