import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/reminders/data/local_notifications_reminder_scheduler.dart';
import 'package:mentorix_app/features/timer/data/local_timer_notifications.dart';

void main() {
  test('id таймера и напоминаний не пересекаются: отмена одних не снимает других', () {
    const reminders = (
      first: LocalNotificationsReminderScheduler.baseId,
      last: LocalNotificationsReminderScheduler.baseId + 6,
    );
    const timer = (
      first: LocalTimerNotifications.firstId,
      last:
          LocalTimerNotifications.firstId + LocalTimerNotifications.maxAlerts - 1,
    );

    final overlap = reminders.first <= timer.last && timer.first <= reminders.last;
    expect(overlap, isFalse);
  });

  test('id напоминаний не меняются: они живут на устройстве между запусками', () {
    expect(LocalNotificationsReminderScheduler.baseId, 7100);
  });
}
