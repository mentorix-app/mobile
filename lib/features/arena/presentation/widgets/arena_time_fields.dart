import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_field.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Поля «мм : сс» для времени комплекса (S-17, Android) — как ввод с клавиатуры в
/// часах Material. Пишет в [timeSec]; пустое поле — ноль.
class ArenaTimeFields extends StatefulWidget {
  const ArenaTimeFields({
    super.key,
    required this.timeSec,
    required this.maxMinutes,
  });

  final ValueNotifier<int> timeSec;
  final int maxMinutes;

  @override
  State<ArenaTimeFields> createState() => _ArenaTimeFieldsState();
}

class _ArenaTimeFieldsState extends State<ArenaTimeFields> {
  late final _minutes = TextEditingController(
    text: '${widget.timeSec.value ~/ 60}',
  );
  late final _seconds = TextEditingController(
    text: (widget.timeSec.value % 60).toString().padLeft(2, '0'),
  );

  @override
  void dispose() {
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _write() => widget.timeSec.value =
      (int.tryParse(_minutes.text) ?? 0) * 60 +
      (int.tryParse(_seconds.text) ?? 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ArenaTimeField(
            controller: _minutes,
            label: l10n.arenaMinutesLabel,
            max: widget.maxMinutes,
            onChanged: _write,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(':', style: Theme.of(context).textTheme.headlineMedium),
        ),
        Expanded(
          child: ArenaTimeField(
            controller: _seconds,
            label: l10n.arenaSecondsLabel,
            max: 59,
            onChanged: _write,
          ),
        ),
      ],
    );
  }
}
