import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_bars_painter.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Столбцы по дням с подписями: у недели — дни недели, у месяца — первая и
/// последняя дата. Для чтения с экрана график пропускается: среднее написано
/// рядом текстом.
class HealthBarChart extends StatelessWidget {
  const HealthBarChart({
    super.key,
    required this.dates,
    required this.values,
    required this.color,
    this.goal,
  });

  final List<DateTime> dates;
  final List<int?> values;
  final Color color;
  final int? goal;

  static const _weekLength = 7;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    final tokens = context.themeExt;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: tokens.mutedForeground);
    final isWeek = dates.length <= _weekLength;

    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppDimens.healthChart,
            child: CustomPaint(
              painter: HealthBarsPainter(
                values: values,
                color: color,
                goalColor: tokens.mutedForeground,
                goal: goal,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (isWeek)
            Row(
              children: [
                for (final date in dates)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(locale).format(date),
                        style: style,
                      ),
                    ),
                  ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormat.MMMd(locale).format(dates.first), style: style),
                Text(DateFormat.MMMd(locale).format(dates.last), style: style),
              ],
            ),
        ],
      ),
    );
  }
}
