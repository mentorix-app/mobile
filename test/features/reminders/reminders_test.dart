import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/reminders/data/repositories/reminders_repository_impl.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/reminder_time_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_external_link_launcher.dart';
import '../../helpers/fake_notification_settings_repository.dart';

class FakeScheduler implements ReminderScheduler, PushPermissionSource {
  bool permission = true;

  /// Служба уведомлений iOS не отвечает.
  bool silent = false;
  final scheduled = <ReminderSettings>[];
  int cancels = 0;

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<bool> isGranted() =>
      silent ? Completer<bool>().future : Future.value(permission);

  @override
  Future<void> schedule(ReminderSettings settings) async => scheduled.add(settings);

  @override
  Future<void> cancelAll() async => cancels++;
}

/// Окно показывается один раз, ответ — «Разрешить».
class _FakePrompt implements PushPermissionPrompt {
  _FakePrompt(this._scheduler);

  final FakeScheduler _scheduler;
  bool _asked = false;

  @override
  Future<bool> canAsk() async => !_asked;

  @override
  Future<bool> askIfPossible() async {
    if (_asked) return false;
    _scheduler.permission = true;
    return _asked = true;
  }
}

void main() {
  late SharedPreferences prefs;
  late FakeNotificationSettingsRepository settings;
  late FakeScheduler scheduler;
  late RemindersRepositoryImpl repo;
  late FakeExternalLinkLauncher launcher;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    scheduler = FakeScheduler();
    settings = FakeNotificationSettingsRepository();
    launcher = FakeExternalLinkLauncher();
    repo = RemindersRepositoryImpl(prefs: prefs, scheduler: scheduler);
  });

  NotificationSettingsCubit cubit({
    bool isIos = true,
    bool telegram = false,
    PushPermissionPrompt? prompt,
  }) =>
      NotificationSettingsCubit(
        repository: repo,
        settings: settings,
        scheduler: scheduler,
        permission: scheduler,
        isIos: isIos,
        telegramLinked: telegram,
        launcher: launcher,
        prompt: prompt,
      );

  test('«Включить push»: сначала системное окно, потом — настройки iPhone', () async {
    scheduler.permission = false;
    final prompt = _FakePrompt(scheduler);
    final c = cubit(prompt: prompt);
    await c.load();
    expect(c.state.channel, NotificationChannel.none);

    await c.enablePush();
    expect(c.state.channel, NotificationChannel.push);
    expect(launcher.opened, isEmpty);

    await c.enablePush();
    expect(launcher.opened, [NotificationSettingsCubit.appSettingsUri]);
    await c.close();
  });

  test('канал по D-17', () {
    NotificationChannel channel(bool ios, bool push, bool tg) =>
        NotificationSettingsCubit.channelFor(isIos: ios, pushGranted: push, telegramLinked: tg);
    expect(channel(true, true, false), NotificationChannel.push);
    expect(channel(true, false, true), NotificationChannel.telegram);
    expect(channel(true, false, false), NotificationChannel.none);
    expect(channel(false, true, true), NotificationChannel.telegram);
    expect(channel(false, false, false), NotificationChannel.none);
  });

  test('напоминание: включение ставит, отказ в разрешении — не включает', () async {
    final c = cubit();
    await c.load();
    expect(c.state.channel, NotificationChannel.push);

    scheduler.permission = false;
    await c.setReminderEnabled(true);
    expect(c.state.reminder.enabled, isFalse);
    expect(c.state.notice, NotificationSettingsNotice.permissionDenied);

    scheduler.permission = true;
    await c.setReminderEnabled(true);
    await c.toggleWeekday(DateTime.sunday);
    await c.setTime(7, 30);
    expect(scheduler.scheduled.last.weekdays, contains(DateTime.sunday));
    expect(scheduler.scheduled.last.hour, 7);

    // Переживает перезапуск.
    final restored = RemindersRepositoryImpl(prefs: prefs, scheduler: scheduler).reminder();
    expect(restored, c.state.reminder);
    await c.close();
  });

  test('без тренеров с программой напоминания снимаются', () async {
    await repo.saveReminder(const ReminderSettings(enabled: true));
    final before = scheduler.scheduled.length;
    await repo.syncWithPrograms(hasProgram: false);
    expect(scheduler.cancels, greaterThan(0));
    await repo.syncWithPrograms(hasProgram: true);
    expect(scheduler.scheduled.length, before + 1);
  });

  test('категории приходят с сервера, выбор уходит целиком', () async {
    settings.stored[NotificationCategory.programUpdates] = false;
    final c = cubit(isIos: false, telegram: true);
    await c.load();
    expect(c.state.channel, NotificationChannel.telegram);
    expect(c.state.categories![NotificationCategory.programUpdates], isFalse);
    await c.setCategory(NotificationCategory.leaderboardReactions, false);
    expect(settings.saved.single, hasLength(NotificationCategory.values.length));
    expect(settings.stored[NotificationCategory.leaderboardReactions], isFalse);
    expect(settings.stored[NotificationCategory.programUpdates], isFalse);
    await c.close();
  });

  test('категории: быстрые переключения — запросы по одному, уходит последнее', () async {
    final c = cubit();
    await c.load();
    settings.gate = Completer();
    final saving = c.setCategory(NotificationCategory.trainerReplies, false);
    await c.setCategory(NotificationCategory.leaderboardNew, false);
    await c.setCategory(NotificationCategory.trainerReplies, true);
    expect(settings.saved, hasLength(1));
    // Экран закрыли, не дождавшись: последний выбор всё равно уходит.
    await c.close();
    settings.gate!.complete();
    await saving;
    expect(settings.saved, hasLength(2));
    expect(settings.stored[NotificationCategory.trainerReplies], isTrue);
    expect(settings.stored[NotificationCategory.leaderboardNew], isFalse);
  });

  test('категории: не сохранилось — назад; не загрузилось — ошибка и повтор', () async {
    settings.failure = const NotificationSettingsNetworkFailure();
    final c = cubit();
    await c.load();
    expect(c.state.categories, isNull);
    expect(c.state.failure, isA<NotificationSettingsNetworkFailure>());
    expect(c.state.channel, NotificationChannel.push);

    settings.failure = null;
    await c.loadCategories();
    expect(c.state.failure, isNull);
    settings.failure = const NotificationSettingsServerUnavailableFailure();
    await c.setCategory(NotificationCategory.trainerReplies, false);
    expect(c.state.categories![NotificationCategory.trainerReplies], isTrue);
    expect(c.state.notice, NotificationSettingsNotice.saveFailed);
    await c.close();
  });

  test('время: шаг 5 минут, перекат через полночь', () {
    expect(ReminderTimePicker.shiftMinutes(23, 55, 1), (0, 0));
    expect(ReminderTimePicker.shiftMinutes(0, 0, -1), (23, 55));
    expect(ReminderTimePicker.shiftMinutes(7, 0, 1), (7, 5));
  });
}
