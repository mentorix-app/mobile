import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/reminders/data/repositories/reminders_repository_impl.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/reminder_time_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements ReminderScheduler, PushPermissionSource {
  bool permission = true;
  final scheduled = <ReminderSettings>[];
  int cancels = 0;

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<bool> isGranted() async => permission;

  @override
  Future<void> schedule(ReminderSettings settings) async => scheduled.add(settings);

  @override
  Future<void> cancelAll() async => cancels++;
}

void main() {
  late SharedPreferences prefs;
  late FakeScheduler scheduler;
  late RemindersRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    scheduler = FakeScheduler();
    repo = RemindersRepositoryImpl(prefs: prefs, scheduler: scheduler);
  });

  NotificationSettingsCubit cubit({bool isIos = true, bool telegram = false}) =>
      NotificationSettingsCubit(
        repository: repo,
        scheduler: scheduler,
        permission: scheduler,
        isIos: isIos,
        telegramLinked: telegram,
      );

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

  test('категории по умолчанию включены и сохраняются', () async {
    final c = cubit(isIos: false, telegram: true);
    await c.load();
    expect(c.state.channel, NotificationChannel.telegram);
    expect(c.state.isOn(NotificationCategory.trainerReplies), isTrue);
    await c.setCategory(NotificationCategory.leaderboardReactions, false);
    expect(repo.categories()[NotificationCategory.leaderboardReactions], isFalse);
    await c.close();
  });

  test('время: шаг 5 минут, перекат через полночь', () {
    expect(ReminderTimePicker.shiftMinutes(23, 55, 1), (0, 0));
    expect(ReminderTimePicker.shiftMinutes(0, 0, -1), (23, 55));
    expect(ReminderTimePicker.shiftMinutes(7, 0, 1), (7, 5));
  });
}
