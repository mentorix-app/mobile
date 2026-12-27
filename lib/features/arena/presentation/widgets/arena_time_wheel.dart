import 'package:flutter/material.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_wheel_column.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Колесо «мм : сс» для времени комплекса (S-17). Контроллеры создаёт и
/// диспозит лист.
class ArenaTimeWheel extends StatelessWidget {
  const ArenaTimeWheel({
    super.key,
    required this.minutes,
    required this.seconds,
    required this.maxMinutes,
  });

  final FixedExtentScrollController minutes;
  final FixedExtentScrollController seconds;
  final int maxMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      color: ext.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return SizedBox(
      height: ArenaTimeWheelColumn.itemExtent * 3.5,
      child: Row(
        children: [
          ArenaTimeWheelColumn(
            controller: minutes,
            count: maxMinutes + 1,
            label: l10n.arenaMinutesLabel,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(':', style: style),
          ),
          ArenaTimeWheelColumn(
            controller: seconds,
            count: 60,
            label: l10n.arenaSecondsLabel,
          ),
        ],
      ),
    );
  }
}
