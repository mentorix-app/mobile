import 'package:flutter/material.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Ссылка «Открыть Неделю 2 · День 3 →» в закрытой карточке табло (R-1.21:
/// результат вносится только в дне).
class ArenaDayLink extends StatelessWidget {
  const ArenaDayLink({super.key, required this.day, required this.onTap});

  final ArenaProgramDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: ArenaPalette.sky(Theme.of(context).brightness),
      ),
      child: Text('${l10n.arenaOpenDay(day.weekNumber, day.dayNumber)} →'),
    );
  }
}
