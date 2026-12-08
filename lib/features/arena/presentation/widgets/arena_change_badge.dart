import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «↓1 обогнали», «↑2», «+3 🔥» — изменение с прошлого просмотра (D-22).
class ArenaChangeBadge extends StatelessWidget {
  const ArenaChangeBadge({super.key, required this.change});

  final ArenaChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final brightness = Theme.of(context).brightness;
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Wrap(
      spacing: AppSpacing.xs,
      alignment: WrapAlignment.end,
      children: [
        if (change.rankDelta > 0)
          Text(
            l10n.arenaDeltaDown(change.rankDelta),
            style: style?.copyWith(color: ext.destructive),
          ),
        if (change.rankDelta < 0)
          Text(
            l10n.arenaDeltaUp(-change.rankDelta),
            style: style?.copyWith(color: ArenaPalette.lime(brightness)),
          ),
        if (change.newReactions > 0)
          Text(
            l10n.arenaReactionsNew(change.newReactions),
            style: style?.copyWith(color: ext.mutedForeground),
          ),
      ],
    );
  }
}
