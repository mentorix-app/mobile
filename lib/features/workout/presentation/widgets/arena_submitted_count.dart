import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «9 из 12 закрыли» под комплексом Арены. Готовая строка для
/// `DayScreenActions.arenaStatusBuilder`: фича Арены знает `submitted_count` и
/// `participants_count` (`GET /client/leaderboards`) и может отдать её рядом
/// со своим стеком аватаров.
class ArenaSubmittedCount extends StatelessWidget {
  const ArenaSubmittedCount({
    super.key,
    required this.submitted,
    required this.participants,
  });

  final int submitted;
  final int participants;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context).dayArenaSubmittedCount(submitted, participants),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: context.themeExt.mutedForeground,
      ),
    );
  }
}
