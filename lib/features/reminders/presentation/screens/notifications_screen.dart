import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';
import 'package:mentorix_app/features/reminders/presentation/notification_settings_failure_message.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/notification_categories_card.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/notification_channel_card.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/reminder_section.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Уведомления» S-27 (MOB-3.3): канал, категории (push и Telegram), локальное
/// напоминание. После возврата из настроек iPhone канал перепроверяется.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<NotificationSettingsCubit>().refreshChannel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<NotificationSettingsCubit>();

    return Scaffold(
      body: BlocConsumer<NotificationSettingsCubit, NotificationSettingsState>(
        listenWhen: (a, b) => a.noticeCount != b.noticeCount,
        listener: (context, state) => switch (state.notice) {
          NotificationSettingsNotice.permissionDenied => AppSnackBar.showWarning(
            context,
            l10n.remindersPermissionDenied,
          ),
          NotificationSettingsNotice.saveFailed => AppSnackBar.showError(
            context,
            state.failure?.message(l10n) ?? l10n.errorUnknown,
          ),
          _ => null,
        },
        builder: (context, state) => SafeArea(
          top: false,
          bottom: false,
          child: CustomScrollView(
            slivers: [
              LargeTitleSliverAppBar(
                title: l10n.remindersTitle,
                leading: context.canPop() ? const AppBackButton() : null,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                sliver: SliverList.list(
                  children: [
                    NotificationChannelCard(
                      isIos: state.isIos,
                      channel: state.channel,
                      onEnablePush: cubit.enablePush,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.remindersCategoriesLabel,
                      style: textTheme.titleSmall,
                    ),
                    Text(
                      l10n.remindersCategoriesNote,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NotificationCategoriesCard(
                      state: state,
                      onChanged: cubit.setCategory,
                      onRetry: cubit.loadCategories,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.remindersWorkoutLabel,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ReminderSection(
                      reminder: state.reminder,
                      onEnabled: cubit.setReminderEnabled,
                      onWeekday: cubit.toggleWeekday,
                      onTime: cubit.setTime,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
              const SliverBottomBarInset(),
            ],
          ),
        ),
      ),
    );
  }
}
