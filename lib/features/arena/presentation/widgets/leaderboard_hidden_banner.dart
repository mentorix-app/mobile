import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_day_link.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Баннер «Твой результат снят тренером» с причиной (R-1.16) и ссылкой в день.
class LeaderboardHiddenBanner extends StatelessWidget {
  const LeaderboardHiddenBanner({
    super.key,
    required this.reason,
    required this.day,
    required this.onOpenDay,
  });

  final String reason;
  final ArenaProgramDay day;
  final VoidCallback onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ext.destructive.withValues(alpha: AppOpacity.faint),
        border: Border.all(
          color: ext.destructive.withValues(alpha: AppOpacity.strong),
        ),
        borderRadius: BorderRadius.circular(AppRadii.component),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: ext.destructive),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.arenaHiddenTitle,
                  style: text.titleSmall?.copyWith(
                    color: ext.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [
                    if (reason.isNotEmpty) l10n.arenaHiddenReason(reason),
                    l10n.arenaHiddenBody,
                  ].join(' '),
                  style: text.bodySmall?.copyWith(color: ext.mutedForeground),
                ),
                ArenaDayLink(day: day, onTap: onOpenDay),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
