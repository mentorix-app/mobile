import 'package:mentorix_app/core/widgets/app_size_transition.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/presentation/today_failure_message.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/presentation/completions_failure_message.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';
import 'package:mentorix_app/features/app_config/presentation/stickers_enabled.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_today_card.dart';
import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/presentation/cubit/arena_changes_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/today/presentation/widgets/arena_changes_card.dart';
import 'package:mentorix_app/features/today/presentation/widgets/last_reply_card.dart';
import 'package:mentorix_app/features/today/presentation/widgets/my_sticker_today_card.dart';
import 'package:mentorix_app/features/today/presentation/widgets/next_workout_section.dart';
import 'package:mentorix_app/features/today/presentation/widgets/week_strip_card.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Сегодня» S-08 — корень вкладки. Блоки грузятся независимо, у каждого свой
/// скелетон и своя ошибка (MOB-7.2). Кубиты создаёт `TodayRouteBuilders.today`.
/// Контент уходит под стеклянную панель, последняя строка — над ней.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, this.onOpenArena, this.showHealth = false});

  /// Health включён флагами; `HealthCubit` даёт оболочка.
  final bool showHealth;

  /// Тап по строке «Арена · с прошлого раза»; `null` — Арена выключена, её
  /// данные не запрашиваются.
  final ValueChanged<ArenaChange>? onOpenArena;

  Future<void> _refresh(BuildContext context) async {
    final next = context.read<NextWorkoutCubit>();
    final reply = context.read<LastReplyCubit>();
    await Future.wait([
      context.read<WeekStripCubit>().refresh(),
      next.load(),
      if (onOpenArena != null) context.read<ArenaChangesCubit>().load(),
      reply.load(force: true),
      if (showHealth) context.read<HealthCubit>().refresh(),
    ]);
    if (!context.mounted) return;

    // Блок без данных показывает ошибку сам. Здесь — случай, когда на экране
    // остались прежние данные: без уведомления они выглядели бы свежими.
    final l10n = AppLocalizations.of(context);
    final message = switch ((next.state, reply.state)) {
      (TodayBlockState(:final TodayFailure failure, data: != null), _) =>
        failure.message(l10n),
      (_, TodayBlockState(:final CompletionsFailure failure, data: != null)) =>
        failure.message(l10n),
      _ => null,
    };
    if (message != null) AppSnackBar.showError(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final date = toBeginningOfSentenceCase(
      DateFormat('EEEE, d MMMM', l10n.localeName).format(DateTime.now()),
    );

    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: AdaptiveRefreshScrollView(
          onRefresh: () => _refresh(context),
          edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
          headerSlivers: [LargeTitleSliverAppBar(title: l10n.todayTitle)],
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverList.list(
                children: [
                  Text(
                    date,
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.themeExt.mutedForeground,
                    ),
                  ),
                  gap,
                  // Блоки приходят в разное время: высота меняется плавно, и
                  // соседи не прыгают.
                  const AppSizeTransition(child: WeekStripCard()),
                  gap,
                  if (stickersEnabled(context))
                    const AppSizeTransition(child: MyStickerTodayCard()),
                  const AppSizeTransition(child: NextWorkoutSection()),
                  gap,
                  if (showHealth)
                    const AppSizeTransition(child: HealthTodayCard()),
                  AppSizeTransition(
                    child: ArenaChangesCard(onOpen: onOpenArena),
                  ),
                  const AppSizeTransition(child: LastReplyCard()),
                  gap,
                ],
              ),
            ),
            const SliverBottomBarInset(),
          ],
        ),
      ),
    );
  }
}
