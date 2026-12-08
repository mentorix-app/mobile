import 'package:equatable/equatable.dart';

/// Локальное напоминание о тренировке (F3 `workout_reminders`): дни недели и
/// время. Сервер для него не нужен.
class ReminderSettings extends Equatable {
  const ReminderSettings({
    this.enabled = false,
    this.weekdays = defaultWeekdays,
    this.hour = 19,
    this.minute = 0,
  });

  /// Пн, Ср, Пт — значение по умолчанию при первом включении.
  static const defaultWeekdays = {
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  };

  final bool enabled;

  /// `DateTime.monday` … `DateTime.sunday`.
  final Set<int> weekdays;
  final int hour;
  final int minute;

  /// Есть что ставить: включено и выбран хотя бы один день.
  bool get isActive => enabled && weekdays.isNotEmpty;

  ReminderSettings copyWith({
    bool? enabled,
    Set<int>? weekdays,
    int? hour,
    int? minute,
  }) => ReminderSettings(
    enabled: enabled ?? this.enabled,
    weekdays: weekdays ?? this.weekdays,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'weekdays': (weekdays.toList()..sort()),
    'hour': hour,
    'minute': minute,
  };

  /// Терпимый разбор сохранённого значения: мусор — значения по умолчанию.
  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    int clamp(Object? value, int max, int fallback) =>
        value is int && value >= 0 && value <= max ? value : fallback;
    final rawDays = json['weekdays'];
    return ReminderSettings(
      enabled: json['enabled'] == true,
      weekdays: rawDays is List
          ? {
              for (final day in rawDays)
                if (day is int && day >= 1 && day <= 7) day,
            }
          : defaultWeekdays,
      hour: clamp(json['hour'], 23, 19),
      minute: clamp(json['minute'], 59, 0),
    );
  }

  @override
  List<Object?> get props => [enabled, weekdays, hour, minute];
}
