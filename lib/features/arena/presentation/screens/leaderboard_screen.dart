import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/core/widgets/error_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/arena_failure_message.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_entry_actions.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_locked_view.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_open_view.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_skeleton.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Рейтинг S-16 вместе с кубитом — для `builder` маршрута
/// `/arena/:leaderboardId`.
class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({
    super.key,
    required this.leaderboardId,
    required this.onOpenDay,
  });

  final String leaderboardId;
  final ValueChanged<ArenaProgramDay> onOpenDay;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<LeaderboardCubit>(param1: leaderboardId)..load(),
      child: LeaderboardScreen(onOpenDay: onOpenDay),
    );
  }
}

/// Рейтинг комплекса (S-16, MOB-1.5/1.6). Состояния: скелетон, закрыт,
/// пустой, снят тренером, не найден («Тренер выключил комплекс»), ошибка.
/// Результат здесь не меняется: ⋯ у своей строки — «Открыть тренировку».
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.onOpenDay});

  final ValueChanged<ArenaProgramDay> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LeaderboardCubit>();

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.arenaTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<LeaderboardCubit, LeaderboardState>(
          listenWhen: (_, state) =>
              state is LeaderboardLoaded && state.notice != null,
          listener: (context, state) => switch (state) {
            LeaderboardLoaded(notice: LeaderboardActionFailed(:final failure)) =>
              AppSnackBar.showError(context, failure.message(l10n)),
            LeaderboardLoaded(notice: LeaderboardReportSent()) =>
              AppSnackBar.showSuccess(context, l10n.arenaReportSent),
            _ => null,
          },
          builder: (context, state) => switch (state) {
            LeaderboardLoading() => const LeaderboardSkeleton(),
            LeaderboardFailed(failure: ArenaNotFoundFailure()) => EmptyState(
              icon: Icons.emoji_events_outlined,
              title: l10n.arenaNotFoundTitle,
            ),
            LeaderboardFailed(:final failure) => ErrorState(
              message: failure.message(l10n),
              onRetry: cubit.load,
            ),
            LeaderboardLoaded(:final leaderboard)
                when leaderboard.locked || leaderboard.isEmpty =>
              SingleChildScrollView(
                child: LeaderboardLockedView(
                  leaderboard: leaderboard,
                  onOpenDay: () => onOpenDay(leaderboard.day),
                ),
              ),
            LeaderboardLoaded(:final leaderboard) => LeaderboardOpenView(
              leaderboard: leaderboard,
              onRefresh: cubit.refresh,
              onOpenDay: () => onOpenDay(leaderboard.day),
              onEntryTap: (entry) => _onEntryTap(context, entry, leaderboard.day),
            ),
          },
        ),
      ),
    );
  }

  Future<void> _onEntryTap(
    BuildContext context,
    LeaderboardEntry entry,
    ArenaProgramDay day,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LeaderboardCubit>();
    if (entry.isMe) {
      final open = await ArenaEntryActions.show<bool>(
        context,
        title: l10n.arenaMoreActions,
        actions: [(label: l10n.arenaOpenWorkout, value: true, destructive: false)],
      );
      if (open == true) onOpenDay(day);
      return;
    }
    final action = await ArenaEntryActions.show<String>(
      context,
      title: entry.displayName,
      actions: [
        (
          label: entry.reactedByMe ? l10n.arenaUnreactAction : l10n.arenaReactAction,
          value: 'react',
          destructive: false,
        ),
        (label: l10n.arenaReportAction, value: 'report', destructive: true),
      ],
    );
    if (!context.mounted) return;
    if (action == 'react') {
      HapticFeedback.lightImpact();
      await cubit.toggleReaction(entry);
    } else if (action == 'report') {
      final reason = await ArenaEntryActions.show<ArenaReportReason>(
        context,
        title: l10n.arenaReportTitle,
        actions: [
          (label: l10n.arenaReportReasonName, value: ArenaReportReason.inappropriateName, destructive: false),
          (label: l10n.arenaReportReasonAvatar, value: ArenaReportReason.inappropriateAvatar, destructive: false),
          (label: l10n.arenaReportReasonFake, value: ArenaReportReason.fakeResult, destructive: false),
          (label: l10n.arenaReportReasonOther, value: ArenaReportReason.other, destructive: false),
        ],
      );
      if (reason != null) await cubit.report(entry, reason);
    }
  }
}
