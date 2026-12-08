/// Результат атлета (`score` в API). У `score` в ответе всегда все поля, лишние —
/// `null`; какие заполнены, определяет [ScoreType].
class ArenaScore {
  const ArenaScore({
    this.timeSec,
    this.isCapped = false,
    this.rounds,
    this.reps,
    this.loadKg,
    this.distanceM,
    this.calories,
  });

  const ArenaScore.time(int this.timeSec)
    : isCapped = false,
      rounds = null,
      reps = null,
      loadKg = null,
      distanceM = null,
      calories = null;

  const ArenaScore.capped(int this.reps)
    : timeSec = null,
      isCapped = true,
      rounds = null,
      loadKg = null,
      distanceM = null,
      calories = null;

  final int? timeSec;
  final bool isCapped;
  final int? rounds;
  final int? reps;
  final double? loadKg;
  final int? distanceM;
  final int? calories;

  @override
  bool operator ==(Object other) =>
      other is ArenaScore &&
      other.timeSec == timeSec &&
      other.isCapped == isCapped &&
      other.rounds == rounds &&
      other.reps == reps &&
      other.loadKg == loadKg &&
      other.distanceM == distanceM &&
      other.calories == calories;

  @override
  int get hashCode =>
      Object.hash(timeSec, isCapped, rounds, reps, loadKg, distanceM, calories);

  @override
  String toString() =>
      'ArenaScore(time: $timeSec, capped: $isCapped, rounds: $rounds, '
      'reps: $reps, kg: $loadKg, m: $distanceM, kcal: $calories)';
}
