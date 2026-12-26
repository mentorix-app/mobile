import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/core/widgets/app_number_input_dialog.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/health/domain/entities/health_goals.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/health_failure_message.dart';
import 'package:mentorix_app/features/health/presentation/health_platform.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_connected_view.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_offer.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-28 «Health» (`/profile/health`): подключить, что читаем, отключить,
/// удалить данные с сервера.
class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  Future<void> _connect(BuildContext context) async {
    final cubit = context.read<HealthCubit>();
    if (await cubit.connect()) await cubit.refresh();
  }

  Future<void> _editGoal(BuildContext context, int current) async {
    final cubit = context.read<HealthCubit>();
    final value = await AppNumberInputDialog.show(
      context,
      title: AppLocalizations.of(context).healthGoalTitle,
      initial: current.toDouble(),
      min: HealthGoals.minSteps.toDouble(),
      max: HealthGoals.maxSteps.toDouble(),
    );
    if (value != null) await cubit.setStepsGoal(value.round());
  }

  Future<void> _disconnect(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HealthCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.healthDisconnectTitle,
      content: l10n.healthDisconnectBody,
      confirmLabel: l10n.healthDisconnectConfirm,
    );
    if (confirmed ?? false) await cubit.disconnect();
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HealthCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.healthDeleteTitle,
      content: l10n.healthDeleteBody,
      confirmLabel: l10n.healthDeleteConfirm,
      destructive: true,
    );
    if (confirmed ?? false) await cubit.deleteServerData();
  }

  void _onNotice(BuildContext context, HealthState state) {
    final l10n = AppLocalizations.of(context);
    switch (state.notice) {
      case HealthNotice.failure:
        AppSnackBar.showError(
          context,
          state.failure?.message(l10n) ?? l10n.errorUnknown,
        );
      case HealthNotice.deleted:
        AppSnackBar.showSuccess(context, l10n.healthDeleted);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<HealthCubit, HealthState>(
              listenWhen: (a, b) => a.noticeCount != b.noticeCount,
              listener: _onNotice,
            ),
            BlocListener<HealthCubit, HealthState>(
              listenWhen: (a, b) => a.lastSyncAt != b.lastSyncAt,
              listener: (context, _) => context.read<HealthStatsCubit>().load(),
            ),
          ],
          child: BlocBuilder<HealthCubit, HealthState>(
            builder: (context, state) {
              final busy = state.action != null;
              return AdaptiveRefreshScrollView(
                onRefresh: () => context.read<HealthCubit>().refresh(),
                edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
                headerSlivers: [
                  LargeTitleSliverAppBar(
                    title: HealthPlatform.name(context, l10n),
                    leading: const AppBackButton(
                      fallbackLocation: RouteNames.profile,
                    ),
                  ),
                ],
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    sliver: SliverList.list(
                      children: [
                        if (state.connected)
                          HealthConnectedView(
                            state: state,
                            onSharing: () =>
                                context.push(RouteNames.profileSharing),
                            onGoal: () => _editGoal(context, state.stepsGoal),
                          )
                        else ...[
                          const HealthOffer(),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                            label: l10n.healthConnectAction,
                            variant: AppButtonVariant.primary,
                            isLoading: state.action == HealthAction.connecting,
                            onPressed: busy ? null : () => _connect(context),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        AppMenuGroup(
                          children: [
                            if (state.connected)
                              AppMenuItem(
                                icon: Icons.link_off_rounded,
                                label: l10n.healthDisconnectAction,
                                onTap: busy ? null : () => _disconnect(context),
                                showChevron: false,
                              ),
                            AppMenuItem(
                              icon: Icons.delete_outline_rounded,
                              label: l10n.healthDeleteAction,
                              destructive: true,
                              onTap: busy ? null : () => _delete(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SliverBottomBarInset(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
