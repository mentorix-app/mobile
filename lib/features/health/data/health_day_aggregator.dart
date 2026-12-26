import 'dart:math' as math;

import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/data/health_sample.dart';

typedef _Interval = ({DateTime from, DateTime to});

/// Замеры → значения по дням (местное время телефона).
abstract final class HealthDayAggregator {
  /// Перерыв короче — та же ночь: проснулся, уснул снова. Длиннее — отдельный
  /// сон (дневной), он относится к своей дате пробуждения.
  static const _sameNightGap = Duration(hours: 3);

  /// Нулевые отрезки пропускаются: Health Connect отвечает нулём и там, где
  /// данных нет, и день без данных стал бы днём с 0 шагов.
  static Map<DateTime, double> sum(Iterable<HealthSample> samples) => {
    for (final MapEntry(:key, :value) in _byDay(
      samples.where((sample) => sample.value > 0),
    ).entries)
      key: value.fold(0, (total, sample) => total + sample.value),
  };

  static Map<DateTime, double> average(Iterable<HealthSample> samples) => {
    for (final MapEntry(:key, :value) in _byDay(samples).entries)
      key:
          value.fold<double>(0, (total, sample) => total + sample.value) /
          value.length,
  };

  /// Последний замер дня.
  static Map<DateTime, double> last(Iterable<HealthSample> samples) => {
    for (final MapEntry(:key, :value) in _byDay(samples).entries)
      key: value.reduce((a, b) => b.from.isBefore(a.from) ? a : b).value,
  };

  /// Минуты сна по дате пробуждения. Часы и телефон пишут одну ночь дважды,
  /// поэтому отрезки сначала объединяются. [awake] вычитается: на Android сон —
  /// вся сессия вместе с пробуждениями.
  static Map<DateTime, int> sleepMinutes({
    required Iterable<HealthSample> asleep,
    Iterable<HealthSample> awake = const [],
  }) {
    final segments = _subtract(_union(asleep), _union(awake));
    final result = <DateTime, int>{};
    var night = Duration.zero;
    DateTime? end;

    void close() {
      if (end case final end?) {
        final day = CalendarDate.dateOnly(end);
        result[day] = (result[day] ?? 0) + night.inMinutes;
      }
      night = Duration.zero;
    }

    for (final segment in segments) {
      if (end != null && segment.from.difference(end) > _sameNightGap) close();
      night += segment.to.difference(segment.from);
      end = segment.to;
    }
    close();
    return result;
  }

  static Map<DateTime, List<HealthSample>> _byDay(
    Iterable<HealthSample> samples,
  ) {
    final result = <DateTime, List<HealthSample>>{};
    for (final sample in samples) {
      result
          .putIfAbsent(CalendarDate.dateOnly(sample.from), () => [])
          .add(sample);
    }
    return result;
  }

  static List<_Interval> _union(Iterable<HealthSample> samples) {
    final sorted = [
      for (final sample in samples)
        if (sample.to.isAfter(sample.from)) (from: sample.from, to: sample.to),
    ]..sort((a, b) => a.from.compareTo(b.from));
    final result = <_Interval>[];
    for (final item in sorted) {
      final previous = result.lastOrNull;
      if (previous == null || item.from.isAfter(previous.to)) {
        result.add(item);
      } else if (item.to.isAfter(previous.to)) {
        result.last = (from: previous.from, to: item.to);
      }
    }
    return result;
  }

  static List<_Interval> _subtract(List<_Interval> from, List<_Interval> cut) {
    final result = <_Interval>[];
    for (final item in from) {
      var start = item.from;
      for (final hole in cut) {
        if (!hole.to.isAfter(start) || !hole.from.isBefore(item.to)) continue;
        if (hole.from.isAfter(start)) result.add((from: start, to: hole.from));
        start = DateTime.fromMillisecondsSinceEpoch(
          math.max(
            start.millisecondsSinceEpoch,
            hole.to.millisecondsSinceEpoch,
          ),
        );
      }
      if (item.to.isAfter(start)) result.add((from: start, to: item.to));
    }
    return result;
  }
}
