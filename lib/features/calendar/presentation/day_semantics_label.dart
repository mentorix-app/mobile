import 'package:intl/intl.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подпись дня для VoiceOver и TalkBack (MOB-6.7, MOB-10.5): «суббота, 28 ноября,
/// 1 тренировка, ждёт ответа тренера, стикер: Бег 8 км…».
String daySemanticsLabel({
  required AppLocalizations l10n,
  required DateTime date,
  required List<DayCompletion> completions,
  required DaySticker? sticker,
  required bool isToday,
}) => [
  DateFormat('EEEE, d MMMM', l10n.localeName).format(date),
  if (isToday) l10n.calendarDayTodayA11y,
  l10n.calendarDayWorkoutsA11y(completions.length),
  if (completions.any((c) => c.awaitsReply)) l10n.calendarDayAwaitingA11y,
  if (sticker != null) l10n.stickerA11y(sticker.text),
].join(', ');
