import 'dart:convert';

import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/arena/data/storage/arena_storage_keys.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [ArenaSeenRepository] в `shared_preferences`: одним JSON-объектом по ключу
/// [ArenaStorageKeys.lastSeen]. Испорченное значение читается как «ничего не
/// видели» — дельта просто не покажется.
class ArenaSeenStorage implements ArenaSeenRepository {
  ArenaSeenStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  Map<String, ArenaSeen> readAll() {
    final raw = _prefs.getString(ArenaStorageKeys.lastSeen);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (value is Map<String, dynamic>)
            key: ArenaSeen(
              rank: value['rank'] is int ? value['rank'] as int : null,
              reactions: value['reactions'] is int
                  ? value['reactions'] as int
                  : 0,
            ),
      };
    } on FormatException catch (e, st) {
      AppLogger.error('arena last seen is corrupted', e, st);
      return {};
    }
  }

  @override
  ArenaSeen? read(String leaderboardId) => readAll()[leaderboardId];

  @override
  Future<void> markSeen(
    String leaderboardId, {
    required int? rank,
    required int reactions,
  }) async {
    final all = readAll()
      ..[leaderboardId] = ArenaSeen(rank: rank, reactions: reactions);
    await _prefs.setString(
      ArenaStorageKeys.lastSeen,
      jsonEncode({
        for (final MapEntry(:key, :value) in all.entries)
          key: {'rank': value.rank, 'reactions': value.reactions},
      }),
    );
  }
}
