import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/error_state.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/presentation/arena_failure_message.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_board_slivers.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_list_skeleton.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Корень вкладки «Арена» (S-15) вместе с кубитом: его создаёт сам — это
/// корень ветки оболочки, отдельного `builder` с кубитом у неё нет.
class ArenaTab extends StatelessWidget {
  const ArenaTab({
    super.key,
    required this.onOpenLeaderboard,
    required this.onOpenDay,
    this.hasTrainer = true,
  });

  final ValueChanged<String> onOpenLeaderboard;
  final ValueChanged<ArenaProgramDay> onOpenDay;
  final bool hasTrainer;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<ArenaListCubit>()..load(),
      child: ArenaScreen(
        onOpenLeaderboard: onOpenLeaderboard,
        onOpenDay: onOpenDay,
        hasTrainer: hasTrainer,
      ),
    );
  }
}

/// Табло Арены (S-15, MOB-1.7): рейтинги комплексов из моих программ, сверху —
/// где что-то изменилось. Результат здесь не вносится (R-1.21): закрытые
/// карточки ведут в день. Кубит — [ArenaListCubit] из дерева.
class ArenaScreen extends StatelessWidget {
  const ArenaScreen({
    super.key,
    required this.onOpenLeaderboard,
    required this.onOpenDay,
    this.hasTrainer = true,
  });

  /// Открыть рейтинг S-16 по `leaderboard_id`.
  final ValueChanged<String> onOpenLeaderboard;

  /// Открыть день программы с комплексом.
  final ValueChanged<ArenaProgramDay> onOpenDay;

  /// Нет тренера — пустое состояние «Нет тренера» (знает оболочка по
  /// `TrainersCubit`).
  final bool hasTrainer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ArenaListCubit>();

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocConsumer<ArenaListCubit, ArenaListState>(
          listenWhen: (_, state) =>
              state is ArenaListLoaded && state.refreshFailure != null,
          listener: (context, state) => switch (state) {
            ArenaListLoaded(refreshFailure: final failure?) =>
              AppSnackBar.showError(context, failure.message(l10n)),
            _ => null,
          },
          builder: (context, state) => switch (state) {
            ArenaListLoading() => const ArenaListSkeleton(),
            ArenaListFailed(:final failure) => ErrorState(
              message: failure.message(l10n),
              onRetry: cubit.load,
            ),
            ArenaListLoaded() => AdaptiveRefreshScrollView(
              onRefresh: cubit.refresh,
              edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
              headerSlivers: [LargeTitleSliverAppBar(title: l10n.arenaTitle)],
              slivers: [
                ArenaBoardSlivers(
                  state: state,
                  hasTrainer: hasTrainer,
                  onProgramSelected: cubit.selectProgram,
                  onOpenLeaderboard: onOpenLeaderboard,
                  onOpenDay: onOpenDay,
                ),
                const SliverBottomBarInset(),
              ],
            ),
          },
        ),
      ),
    );
  }
}
