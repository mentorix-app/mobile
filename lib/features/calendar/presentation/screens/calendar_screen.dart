import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/calendar_month_view.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Календарь месяца отдельным экраном — пока сегмент «Тренировки» вкладки
/// «Прогресс» не собран веткой shell; там же используется [CalendarMonthView].
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: AdaptiveRefreshScrollView(
          onRefresh: context.read<CalendarMonthCubit>().refresh,
          headerSlivers: [LargeTitleSliverAppBar(title: l10n.calendarTitle)],
          slivers: const [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: CalendarMonthView(),
            ),
            SliverBottomBarInset(),
          ],
        ),
      ),
    );
  }
}
