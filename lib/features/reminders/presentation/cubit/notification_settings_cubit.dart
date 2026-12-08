import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';

/// S-27: канал (D-17), категории (пока на устройстве, до BE-3.2) и локальное
/// напоминание о тренировке.
class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit({
    required RemindersRepository repository,
    required ReminderScheduler scheduler,
    required PushPermissionSource permission,
    required bool isIos,
    required bool telegramLinked,
  }) : _repository = repository,
       _scheduler = scheduler,
       _permission = permission,
       _telegramLinked = telegramLinked,
       super(NotificationSettingsState(isIos: isIos));

  final RemindersRepository _repository;
  final ReminderScheduler _scheduler;
  final PushPermissionSource _permission;
  final bool _telegramLinked;

  Future<void> load() async {
    emit(
      state.copyWith(
        categories: _repository.categories(),
        reminder: _repository.reminder(),
      ),
    );
    await refreshChannel();
  }

  /// Перепроверить разрешение — после возврата из настроек iPhone.
  Future<void> refreshChannel() async {
    final granted = state.isIos && await _permission.isGranted();
    if (isClosed) return;
    emit(state.copyWith(channel: channelFor(isIos: state.isIos, pushGranted: granted, telegramLinked: _telegramLinked)));
  }

  static NotificationChannel channelFor({
    required bool isIos,
    required bool pushGranted,
    required bool telegramLinked,
  }) {
    if (isIos && pushGranted) return NotificationChannel.push;
    return telegramLinked ? NotificationChannel.telegram : NotificationChannel.none;
  }

  Future<void> setCategory(NotificationCategory category, bool enabled) async {
    final categories = {...state.categories, category: enabled};
    emit(state.copyWith(categories: categories));
    await _repository.saveCategories(categories);
  }

  /// Включение спрашивает разрешение здесь, в контексте (CLAUDE.md, раздел 9).
  /// Отказ — напоминание остаётся выключенным, экран говорит почему.
  Future<void> setReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _scheduler.requestPermission();
      if (isClosed) return;
      if (!granted) {
        emit(state.copyWith(notice: NotificationSettingsNotice.permissionDenied));
        return;
      }
    }
    await _saveReminder(state.reminder.copyWith(enabled: enabled));
  }

  Future<void> toggleWeekday(int weekday) {
    final days = {...state.reminder.weekdays};
    if (!days.remove(weekday)) days.add(weekday);
    return _saveReminder(state.reminder.copyWith(weekdays: days));
  }

  Future<void> setTime(int hour, int minute) =>
      _saveReminder(state.reminder.copyWith(hour: hour, minute: minute));

  Future<void> _saveReminder(ReminderSettings reminder) async {
    emit(state.copyWith(reminder: reminder));
    await _repository.saveReminder(reminder);
  }
}
