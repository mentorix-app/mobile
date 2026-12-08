import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_row.dart';

/// Своя строка, закреплённая внизу, когда в списке она вне экрана (MOB-1.5).
class LeaderboardPinnedRow extends StatelessWidget {
  const LeaderboardPinnedRow({
    super.key,
    required this.entry,
    required this.scoreType,
    required this.onTap,
  });

  final LeaderboardEntry entry;
  final ScoreType scoreType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ext.background,
        border: Border(top: BorderSide(color: ext.border)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xs + MediaQuery.paddingOf(context).bottom,
        ),
        child: LeaderboardRow(entry: entry, scoreType: scoreType, onTap: onTap),
      ),
    );
  }
}
