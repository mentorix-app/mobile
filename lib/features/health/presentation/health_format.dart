import 'package:intl/intl.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Показатели Health строкой. Нет данных — прочерк, а не ноль.
abstract final class HealthFormat {
  static const noData = '—';

  static String number(AppLocalizations l10n, int? value) => value == null
      ? noData
      : NumberFormat.decimalPattern(l10n.localeName).format(value);

  static String energy(AppLocalizations l10n, int? value) =>
      value == null ? noData : l10n.healthKcal(number(l10n, value));

  static String sleep(AppLocalizations l10n, int? minutes) => minutes == null
      ? noData
      : l10n.healthSleepValue(minutes ~/ 60, minutes % 60);

  static String heartRate(AppLocalizations l10n, int? value) =>
      value == null ? noData : l10n.healthBpm(value);

  static String weight(AppLocalizations l10n, double? value) => value == null
      ? noData
      : l10n.healthKg(NumberFormat('0.#', l10n.localeName).format(value));

  static String weightChange(AppLocalizations l10n, double value) =>
      l10n.healthWeightChange(
        NumberFormat('+0.#;−0.#;0', l10n.localeName).format(value),
      );
}
