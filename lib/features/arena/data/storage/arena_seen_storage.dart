import 'dart:async';
import 'dart:convert';

import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [ArenaSeenRepository] в `shared_preferences`: одним JSON-объектом по ключу
/// [StorageKeys.arenaLastSeen]. Испорченное значение читается как «ничего не
/// видели» — дельта просто не покажется.
class ArenaSeenStorage implements ArenaSeenRepository {
  ArenaSeenStorage(this._prefs);

  final SharedPreferences _prefs;

  /// Живёт столько же, сколько приложение (singleton).
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<String> get changes => _changes.stream;

  @override
  Map<String, ArenaSeen> readAll() {
    final raw = _prefs.getString(StorageKeys.arenaLastSeen);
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
  }) => _update(
    leaderboardId,
    readAll()..[leaderboardId] = ArenaSeen(rank: rank, reactions: reactions),
  );

  @override
  Future<void> forget(String leaderboardId) =>
      _update(leaderboardId, readAll()..remove(leaderboardId));

  Future<void> _update(String leaderboardId, Map<String, ArenaSeen> all) async {
    await _prefs.setString(
      StorageKeys.arenaLastSeen,
      jsonEncode({
        for (final MapEntry(:key, :value) in all.entries)
          key: {'rank': value.rank, 'reactions': value.reactions},
      }),
    );
    _changes.add(leaderboardId);
  }
}
