import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';

/// Разовое событие экрана для уведомления (`listenWhen` по смене).
enum NotificationSettingsNotice { permissionDenied }

/// Экран «Уведомления» S-27 (MOB-3.3).
class NotificationSettingsState extends Equatable {
  const NotificationSettingsState({
    required this.isIos,
    this.channel,
    this.categories = const {},
    this.reminder = const ReminderSettings(),
    this.notice,
    this.noticeCount = 0,
  });

  final bool isIos;

  /// `null`, пока разрешение проверяется.
  final NotificationChannel? channel;
  final Map<NotificationCategory, bool> categories;
  final ReminderSettings reminder;
  final NotificationSettingsNotice? notice;

  /// Растёт с каждым событием: одно и то же событие дважды тоже показывается.
  final int noticeCount;

  bool isOn(NotificationCategory category) => categories[category] ?? true;

  NotificationSettingsState copyWith({
    NotificationChannel? channel,
    Map<NotificationCategory, bool>? categories,
    ReminderSettings? reminder,
    NotificationSettingsNotice? notice,
  }) => NotificationSettingsState(
    isIos: isIos,
    channel: channel ?? this.channel,
    categories: categories ?? this.categories,
    reminder: reminder ?? this.reminder,
    notice: notice ?? this.notice,
    noticeCount: notice == null ? noticeCount : noticeCount + 1,
  );

  @override
  List<Object?> get props => [
    isIos,
    channel,
    categories,
    reminder,
    notice,
    noticeCount,
  ];
}
