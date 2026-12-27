import 'package:flutter/material.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_header.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_hidden_banner.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_pinned_row.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_podium.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Открытый рейтинг (S-16): подиум, список, «Ещё не закрыли: N»; своя строка
/// закрепляется внизу, пока в списке её не видно. Снятый результат — баннер
/// с причиной, своей строки нет.
class LeaderboardOpenView extends StatefulWidget {
  const LeaderboardOpenView({
    super.key,
    required this.leaderboard,
    required this.onRefresh,
    required this.onEntryTap,
    required this.onOpenDay,
  });

  final Leaderboard leaderboard;
  final Future<void> Function() onRefresh;
  final ValueChanged<LeaderboardEntry> onEntryTap;
  final VoidCallback onOpenDay;

  @override
  State<LeaderboardOpenView> createState() => _LeaderboardOpenViewState();
}

class _LeaderboardOpenViewState extends State<LeaderboardOpenView> {
  final _controller = ScrollController();
  final _myRowKey = GlobalKey();
  final _myRowVisible = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_checkMyRow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMyRow());
  }

  @override
  void didUpdateWidget(LeaderboardOpenView oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMyRow());
  }

  @override
  void dispose() {
    _controller.dispose();
    _myRowVisible.dispose();
    super.dispose();
  }

  /// Своя строка видна, если она построена и целиком на экране выше нижней
  /// кромки области прокрутки.
  void _checkMyRow() {
    if (!mounted) return;
    final row = _myRowKey.currentContext?.findRenderObject();
    final view = context.findRenderObject();
    if (row is! RenderBox || view is! RenderBox || !row.attached) {
      _myRowVisible.value = false;
      return;
    }
    final top = row.localToGlobal(Offset.zero, ancestor: view).dy;
    final bottom = top + row.size.height;
    final viewBottom = view.size.height - MediaQuery.paddingOf(context).bottom;
    // Сверху строку закрывает свёрнутая шапка.
    final viewTop = LargeTitleSliverAppBar.collapsedExtent(context);
    _myRowVisible.value = top >= viewTop && bottom <= viewBottom;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final b = widget.leaderboard;
    final rest = b.entries.length > 3 ? b.entries.sublist(3) : const <LeaderboardEntry>[];
    final me = b.myEntry;
    final hidden = b.myResult?.hidden;

    return Column(
      children: [
        Expanded(
          child: AdaptiveRefreshScrollView(
            controller: _controller,
            onRefresh: widget.onRefresh,
            edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
            headerSlivers: [
              LargeTitleSliverAppBar(
                title: b.title,
                leading: const AppBackButton(
                  fallbackLocation: RouteNames.arena,
                ),
              ),
            ],
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                sliver: SliverList.list(
                  children: [
                    LeaderboardHeader(leaderboard: b),
                    if (hidden != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      LeaderboardHiddenBanner(
                        reason: hidden.reason,
                        day: b.day,
                        onOpenDay: widget.onOpenDay,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    LeaderboardPodium(
                      key: me != null && me.rank <= 3 ? _myRowKey : null,
                      entries: b.entries,
                      scoreType: b.scoreType,
                      onTap: widget.onEntryTap,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList.builder(
                  itemCount: rest.length,
                  itemBuilder: (context, i) {
                    final entry = rest[i];
                    return KeyedSubtree(
                      key: ValueKey(entry.resultId),
                      child: LeaderboardRow(
                        key: entry.isMe ? _myRowKey : null,
                        entry: entry,
                        scoreType: b.scoreType,
                        onTap: () => widget.onEntryTap(entry),
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    [
                      if (hidden != null) l10n.arenaHiddenFootnote,
                      if (b.notSubmittedCount > 0)
                        l10n.arenaNotSubmitted(b.notSubmittedCount),
                      l10n.arenaRowHint,
                    ].join(' · '),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ext.mutedForeground,
                    ),
                  ),
                ),
              ),
              const SliverBottomBarInset(),
            ],
          ),
        ),
        if (me != null)
          ValueListenableBuilder<bool>(
            valueListenable: _myRowVisible,
            builder: (context, visible, _) => visible
                ? const SizedBox.shrink()
                : LeaderboardPinnedRow(
                    entry: me,
                    scoreType: b.scoreType,
                    onTap: () => widget.onEntryTap(me),
                  ),
          ),
      ],
    );
  }
}
