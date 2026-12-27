import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/large_title_frame.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/core/widgets/error_state.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/auth/presentation/auth_failure_message.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/health_sharing_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

class HealthSharingScreen extends StatelessWidget {
  const HealthSharingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HealthSharingCubit>();
    const back = AppBackButton(fallbackLocation: RouteNames.profile);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: BlocConsumer<HealthSharingCubit, HealthSharingState>(
          listener: (context, state) => switch (state) {
            HealthSharingLoaded(failure: final failure?) =>
              AppSnackBar.showError(context, failure.message(l10n)),
            _ => null,
          },
          builder: (context, state) => switch (state) {
            HealthSharingLoading() => LargeTitleFrame(
              title: l10n.healthSharingTitle,
              leading: back,
              child: const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: SkeletonBox(height: AppDimens.skeletonCardSm),
                ),
              ),
            ),
            HealthSharingFailed(:final failure) => LargeTitleFrame(
              title: l10n.healthSharingTitle,
              leading: back,
              child: ErrorState(
                message: failure.message(l10n),
                onRetry: cubit.load,
              ),
            ),
            HealthSharingLoaded(:final trainers) when trainers.isEmpty =>
              LargeTitleFrame(
                title: l10n.healthSharingTitle,
                leading: back,
                child: EmptyState(
                  icon: Icons.shield_outlined,
                  title: l10n.trainersEmptyTitle,
                ),
              ),
            HealthSharingLoaded(:final trainers, :final pending) =>
              CustomScrollView(
                slivers: [
                  LargeTitleSliverAppBar(
                    title: l10n.healthSharingTitle,
                    leading: back,
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    sliver: SliverList.separated(
                      itemCount: trainers.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final trainer = trainers[index];
                        return HealthSharingRow(
                          key: ValueKey(trainer.trainerId),
                          trainer: trainer,
                          onChanged: pending.contains(trainer.trainerId)
                              ? null
                              : (value) =>
                                    cubit.toggle(trainer.trainerId, value),
                        );
                      },
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        l10n.healthSharingHint,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.themeExt.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          },
        ),
      ),
    );
  }
}
