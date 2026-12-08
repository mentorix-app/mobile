/// Что атлет видел в Арене в прошлый раз (D-22): место и число 🔥. Хранится на
/// устройстве, дельта «↓1 обогнали» считается от него.
class ArenaSeen {
  const ArenaSeen({required this.rank, required this.reactions});

  final int? rank;
  final int reactions;
}

/// Изменение с прошлого просмотра.
class ArenaChange {
  const ArenaChange({this.rankDelta = 0, this.newReactions = 0});

  /// `> 0` — место ухудшилось (обогнали на столько мест), `< 0` — улучшилось.
  final int rankDelta;

  /// Новые 🔥 с прошлого просмотра.
  final int newReactions;

  static const none = ArenaChange();

  bool get hasChange => rankDelta != 0 || newReactions > 0;

  /// Дельта к [seen]. Нет сохранённого — изменений нет: первый просмотр ничего
  /// не сообщает.
  static ArenaChange between({
    required ArenaSeen? seen,
    required int? rank,
    required int reactions,
  }) {
    if (seen == null) return none;
    final rankDelta = seen.rank != null && rank != null ? rank - seen.rank! : 0;
    final added = reactions - seen.reactions;
    return ArenaChange(rankDelta: rankDelta, newReactions: added > 0 ? added : 0);
  }
}
