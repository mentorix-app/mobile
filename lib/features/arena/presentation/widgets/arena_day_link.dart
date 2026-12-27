import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_text_action.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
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
    return AppTextAction(
      label: '${l10n.arenaOpenDay(day.weekNumber, day.dayNumber)} →',
      color: context.themeExt.brand.skyText,
      onPressed: onTap,
    );
  }
}
