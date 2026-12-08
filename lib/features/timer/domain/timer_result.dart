import 'package:equatable/equatable.dart';

/// Итог таймера, который экран отдаёт наружу (S-17, черновик S-14).
///
/// [timeSec] — время работы без пауз и без отсчёта перед стартом; у истёкшего
/// кэпа — сам кэп и [isCapped]. [rounds] — счётчик раундов: у AMRAP — сколько
/// раундов закрыто тапом, у For Time — номер раунда, до которого дошёл атлет,
/// у EMOM и интервалов — сколько раундов начато; у секундомера — `null`.
class TimerResult extends Equatable {
  const TimerResult({
    required this.timeSec,
    this.isCapped = false,
    this.rounds,
  });

  final int timeSec;
  final bool isCapped;
  final int? rounds;

  @override
  List<Object?> get props => [timeSec, isCapped, rounds];
}
