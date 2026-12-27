import 'package:flutter/widgets.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_number_stepper.dart';

/// Черновик формы S-17: контроллеры полей и «не уложился в кэп». Создаёт и
/// диспозит лист. Предзаполнение — из таймера, иначе из своего результата.
class ArenaResultDraft {
  ArenaResultDraft._({
    required int timeSec,
    required bool capped,
    required String primary,
    required String secondary,
    required String note,
  }) : timeSec = ValueNotifier(timeSec),
       capped = ValueNotifier(capped),
       primary = TextEditingController(text: primary),
       secondary = TextEditingController(text: secondary),
       note = TextEditingController(text: note);

  factory ArenaResultDraft.from(ArenaResultRequest request) {
    final timer = request.timerResult;
    final current = request.currentScore;
    final hasCap = request.timeCapSec != null;
    final capped = hasCap && (timer?.isCapped ?? current?.isCapped ?? false);
    String num(Object? v) => v == null ? '' : '$v';
    final primary = switch (request.scoreType) {
      ScoreType.time => num(capped ? current?.reps : null),
      ScoreType.roundsReps => num(timer?.rounds ?? current?.rounds ?? 0),
      ScoreType.reps => num(current?.reps),
      ScoreType.loadKg => num(
        current?.loadKg == null
            ? null
            : (current!.loadKg! == current.loadKg!.roundToDouble()
                  ? current.loadKg!.toInt()
                  : current.loadKg),
      ),
      ScoreType.distanceM => num(current?.distanceM),
      ScoreType.calories => num(current?.calories),
    };
    return ArenaResultDraft._(
      timeSec: timer?.timeSec ?? current?.timeSec ?? 0,
      capped: capped,
      primary: primary,
      secondary: request.scoreType == ScoreType.roundsReps
          ? num(current?.reps ?? 0)
          : '',
      note: request.currentNote,
    );
  }

  /// Время комплекса, с. Пишут барабан iOS (`ArenaTimeWheel`) или поля Android
  /// (`ArenaTimeFields`).
  final ValueNotifier<int> timeSec;
  final ValueNotifier<bool> capped;

  /// Основное число: повторы при кэпе, раунды, повторы, кг, метры, ккал.
  final TextEditingController primary;

  /// Повторы в неполном раунде (`rounds_reps`).
  final TextEditingController secondary;
  final TextEditingController note;

  /// Результат из полей или `null`, если нужное поле пустое.
  ArenaScore? score(ScoreType type) {
    final a = ArenaNumberStepper.parse(primary.text);
    final b = ArenaNumberStepper.parse(secondary.text);
    int? whole(num? v) => v == null || v != v.truncate() ? null : v.toInt();
    return switch (type) {
      ScoreType.time when capped.value =>
        whole(a) == null ? null : ArenaScore.capped(whole(a)!),
      ScoreType.time => ArenaScore.time(timeSec.value),
      ScoreType.roundsReps =>
        whole(a) == null || whole(b) == null
            ? null
            : ArenaScore(rounds: whole(a), reps: whole(b)),
      ScoreType.reps => whole(a) == null ? null : ArenaScore(reps: whole(a)),
      ScoreType.loadKg => a == null ? null : ArenaScore(loadKg: a.toDouble()),
      ScoreType.distanceM =>
        whole(a) == null ? null : ArenaScore(distanceM: whole(a)),
      ScoreType.calories =>
        whole(a) == null ? null : ArenaScore(calories: whole(a)),
    };
  }

  void dispose() {
    timeSec.dispose();
    capped.dispose();
    primary.dispose();
    secondary.dispose();
    note.dispose();
  }
}
