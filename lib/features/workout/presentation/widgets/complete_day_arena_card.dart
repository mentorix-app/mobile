import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/gradient_border_card.dart';

/// Комплекс Арены в отметке дня (S-14, MOB-1.8): статус и «Внести результат».
/// Отметку не блокирует. Содержимое даёт фича Арены через [actions].
class CompleteDayArenaCard extends StatelessWidget {
  const CompleteDayArenaCard({
    super.key,
    required this.ref,
    required this.actions,
  });

  final DayBlockRef ref;
  final DayScreenActions actions;

  @override
  Widget build(BuildContext context) {
    final status = actions.arenaStatusBuilder?.call(context, ref);
    final action = actions.arenaActionBuilder?.call(context, ref);
    final card = GradientBorderCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '🏆 ${ref.block.leaderboard?.title ?? ''}'.trim(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (status != null) ...[
            const SizedBox(height: AppSpacing.sm),
            status,
          ],
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action,
          ],
        ],
      ),
    );

    return actions.arenaScopeBuilder?.call(context, ref, card) ?? card;
  }
}
