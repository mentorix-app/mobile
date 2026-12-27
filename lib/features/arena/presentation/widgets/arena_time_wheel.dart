import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_wheel_theme.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_wheel_column.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Барабан «мм : сс» для времени комплекса (S-17, iOS). Пишет в [timeSec].
class ArenaTimeWheel extends StatefulWidget {
  const ArenaTimeWheel({
    super.key,
    required this.timeSec,
    required this.maxMinutes,
  });

  final ValueNotifier<int> timeSec;
  final int maxMinutes;

  @override
  State<ArenaTimeWheel> createState() => _ArenaTimeWheelState();
}

class _ArenaTimeWheelState extends State<ArenaTimeWheel> {
  late final _minutes = FixedExtentScrollController(
    initialItem: widget.timeSec.value ~/ 60,
  );
  late final _seconds = FixedExtentScrollController(
    initialItem: widget.timeSec.value % 60,
  );

  @override
  void dispose() {
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _setMinutes(int minutes) =>
      widget.timeSec.value = minutes * 60 + widget.timeSec.value % 60;

  void _setSeconds(int seconds) =>
      widget.timeSec.value = widget.timeSec.value ~/ 60 * 60 + seconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      color: ext.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return AppWheelTheme(
      child: SizedBox(
        height: ArenaTimeWheelColumn.itemExtent * 3.5,
        child: Row(
          children: [
            ArenaTimeWheelColumn(
              controller: _minutes,
              count: widget.maxMinutes + 1,
              onChanged: _setMinutes,
              label: l10n.arenaMinutesLabel,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(':', style: style),
            ),
            ArenaTimeWheelColumn(
              controller: _seconds,
              count: 60,
              onChanged: _setSeconds,
              label: l10n.arenaSecondsLabel,
            ),
          ],
        ),
      ),
    );
  }
}
