import 'dart:convert';

import 'package:mentorix_app/features/reminders/data/reminders_storage_keys.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RemindersRepositoryImpl implements RemindersRepository {
  RemindersRepositoryImpl({
    required SharedPreferences prefs,
    required ReminderScheduler scheduler,
  }) : _prefs = prefs,
       _scheduler = scheduler;

  final SharedPreferences _prefs;
  final ReminderScheduler _scheduler;

  @override
  ReminderSettings reminder() {
    final raw = _prefs.getString(RemindersStorageKeys.reminder);
    if (raw == null) return const ReminderSettings();
    try {
      final json = jsonDecode(raw);
      return json is Map<String, dynamic>
          ? ReminderSettings.fromJson(json)
          : const ReminderSettings();
    } on FormatException {
      return const ReminderSettings();
    }
  }

  bool get _hasProgram =>
      _prefs.getBool(RemindersStorageKeys.hasProgram) ?? true;

  @override
  Future<void> saveReminder(ReminderSettings settings) async {
    await _prefs.setString(
      RemindersStorageKeys.reminder,
      jsonEncode(settings.toJson()),
    );
    await _apply(settings);
  }

  @override
  Map<NotificationCategory, bool> categories() {
    final raw = _prefs.getString(RemindersStorageKeys.categories);
    Map<String, dynamic> json = const {};
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) json = decoded;
      } on FormatException {
        json = const {};
      }
    }
    return {
      for (final category in NotificationCategory.values)
        category: json[category.key] is bool ? json[category.key] as bool : true,
    };
  }

  @override
  Future<void> saveCategories(Map<NotificationCategory, bool> categories) =>
      _prefs.setString(
        RemindersStorageKeys.categories,
        jsonEncode({
          for (final entry in categories.entries) entry.key.key: entry.value,
        }),
      );

  @override
  Future<void> syncWithPrograms({required bool hasProgram}) async {
    if (_prefs.getBool(RemindersStorageKeys.hasProgram) == hasProgram) return;
    await _prefs.setBool(RemindersStorageKeys.hasProgram, hasProgram);
    await _apply(reminder());
  }

  Future<void> _apply(ReminderSettings settings) => settings.isActive && _hasProgram
      ? _scheduler.schedule(settings)
      : _scheduler.cancelAll();
}
