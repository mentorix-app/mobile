import 'dart:convert';

import 'package:mentorix_app/core/storage/storage_keys.dart';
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
    final raw = _prefs.getString(StorageKeys.workoutReminder);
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
      _prefs.getBool(StorageKeys.remindersHasProgram) ?? true;

  @override
  Future<void> saveReminder(ReminderSettings settings) async {
    await _prefs.setString(
      StorageKeys.workoutReminder,
      jsonEncode(settings.toJson()),
    );
    await _apply(settings);
  }

  @override
  Future<void> syncWithPrograms({required bool hasProgram}) async {
    if (_prefs.getBool(StorageKeys.remindersHasProgram) == hasProgram) return;
    await _prefs.setBool(StorageKeys.remindersHasProgram, hasProgram);
    await _apply(reminder());
  }

  Future<void> _apply(ReminderSettings settings) => settings.isActive && _hasProgram
      ? _scheduler.schedule(settings)
      : _scheduler.cancelAll();
}
