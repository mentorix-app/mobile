import 'package:intl/intl.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Сегодня», «вчера», «3 дня назад», дальше двух недель — дата. Сравниваются
/// календарные дни в часовом поясе устройства.
String lastWorkoutLabel(
  AppLocalizations l10n,
  DateTime completedAt, {
  required DateTime now,
}) {
  final local = completedAt.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final today = DateTime(now.year, now.month, now.day);
  final days = today.difference(day).inDays;

  return switch (days) {
    <= 0 => l10n.trainersLastWorkoutToday,
    1 => l10n.trainersLastWorkoutYesterday,
    < 14 => l10n.trainersLastWorkoutDaysAgo(days),
    _ => DateFormat.MMMd(l10n.localeName).format(local),
  };
}
