import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/notification_settings_repository.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';

/// S-27: канал (D-17), категории на сервере (BE-3.2) и локальное напоминание о
/// тренировке.
class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit({
    required RemindersRepository repository,
    required NotificationSettingsRepository settings,
    required ReminderScheduler scheduler,
    required PushPermissionSource permission,
    required bool isIos,
    required bool telegramLinked,
    required ExternalLinkLauncher launcher,
    PushPermissionPrompt? prompt,
  }) : _repository = repository,
       _settings = settings,
       _scheduler = scheduler,
       _permission = permission,
       _telegramLinked = telegramLinked,
       _launcher = launcher,
       _prompt = prompt,
       super(NotificationSettingsState(isIos: isIos));

  final RemindersRepository _repository;
  final NotificationSettingsRepository _settings;
  final ReminderScheduler _scheduler;
  final PushPermissionSource _permission;
  final bool _telegramLinked;
  final ExternalLinkLauncher _launcher;

  /// Только iOS: на Android push нет.
  final PushPermissionPrompt? _prompt;

  /// Что сохранено на сервере и что выбрано на экране.
  Map<NotificationCategory, bool>? _stored;
  Map<NotificationCategory, bool>? _wanted;
  bool _isSaving = false;

  /// Системные настройки приложения на iOS (`openSettingsURLString`).
  static final appSettingsUri = Uri.parse('app-settings:');

  Future<void> load() async {
    emit(state.copyWith(reminder: _repository.reminder()));
    await Future.wait([refreshChannel(), loadCategories()]);
  }

  /// Первая загрузка и «Повторить» после ошибки.
  Future<void> loadCategories() async {
    emit(state.copyWith(failure: () => null));
    try {
      final categories = _stored = await _settings.load();
      if (isClosed) return;
      emit(state.copyWith(categories: categories));
    } on NotificationSettingsFailure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(failure: () => failure));
    }
  }

  /// Перепроверить разрешение — после возврата из настроек iPhone.
  Future<void> refreshChannel() async {
    final granted = state.isIos && await _permission.isGranted();
    if (isClosed) return;
    emit(state.copyWith(channel: channelFor(isIos: state.isIos, pushGranted: granted, telegramLinked: _telegramLinked)));
  }

  /// «Включить push»: системное окно, а если его уже показывали — настройки iPhone
  /// (после возврата экран перепроверит канал сам).
  Future<void> enablePush() async {
    if (await _prompt?.askIfPossible() ?? false) {
      if (isClosed) return;
      await refreshChannel();
      return;
    }
    await _launcher.open(appSettingsUri);
  }

  static NotificationChannel channelFor({
    required bool isIos,
    required bool pushGranted,
    required bool telegramLinked,
  }) {
    if (isIos && pushGranted) return NotificationChannel.push;
    return telegramLinked ? NotificationChannel.telegram : NotificationChannel.none;
  }

  /// Переключатель меняется сразу. `PUT` заменяет все категории, поэтому запросы
  /// идут по одному: изменения за время запроса уходят следующим. Ошибка — назад
  /// к тому, что сохранено на сервере.
  Future<void> setCategory(NotificationCategory category, bool enabled) async {
    final current = state.categories;
    if (current == null) return;
    var wanted = _wanted = {...current, category: enabled};
    emit(state.copyWith(categories: wanted, failure: () => null));
    if (_isSaving) return;

    _isSaving = true;
    try {
      // Экран могли закрыть: последний выбор всё равно должен уйти.
      do {
        wanted = _wanted!;
        _stored = await _settings.save(wanted);
      } while (!mapEquals(_wanted, wanted));
      if (isClosed) return;
      emit(state.copyWith(categories: _stored));
    } on NotificationSettingsFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          categories: _stored,
          failure: () => failure,
          notice: NotificationSettingsNotice.saveFailed,
        ),
      );
    } finally {
      _isSaving = false;
    }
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
