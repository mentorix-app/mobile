import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Время для длительности и лимита: целые минуты — «12 мин», меньше минуты —
/// «45 сек», иначе «1 мин 30 сек». Секунды не больше нуля сюда не приходят
/// (модель превращает их в `null`).
String formatBlockDuration(AppLocalizations l10n, int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;

  if (minutes == 0) return l10n.blockTimeSeconds(seconds);
  if (seconds == 0) return l10n.blockTimeMinutes(minutes);
  return l10n.blockTimeMinSec(minutes, seconds);
}

/// Время работы и отдыха интервалов: «0:40», «1:05» — минуты и две цифры секунд,
/// без единиц, поэтому от языка не зависит.
String formatBlockClock(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Параметры блока для шапки, по порядку: раунды, длительность, лимит времени,
/// работа / отдых. Показывается только то, что задано, поэтому одна функция
/// годится для всех типов: суперсет и EMOM — раунды, AMRAP — длительность,
/// For Time — раунды и лимит, интервалы — раунды и работа / отдых. Отдых 0 или
/// без значения (`restSec == null`) не показывается. Пусто — у блока нет
/// параметров (чиппер, старый формат).
List<String> blockParams(AppLocalizations l10n, ProgramBlock block) {
  final rounds = block.rounds;
  final duration = block.durationSec;
  final timeCap = block.timeCapSec;
  final work = block.workSec;
  final rest = block.restSec;

  return [
    if (rounds != null) l10n.blockRoundsParam(rounds),
    if (duration != null) formatBlockDuration(l10n, duration),
    if (timeCap != null)
      l10n.blockTimeCapParam(formatBlockDuration(l10n, timeCap)),
    if (work != null || rest != null)
      [
        if (work != null) l10n.blockWorkParam(formatBlockClock(work)),
        if (rest != null) l10n.blockRestParam(formatBlockClock(rest)),
      ].join(' / '),
  ];
}
