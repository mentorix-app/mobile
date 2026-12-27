import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/pinned_action_bar.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:mentorix_app/features/health/presentation/health_failure_message.dart';
import 'package:mentorix_app/features/health/presentation/health_platform.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_offer.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-06: последний шаг онбординга, можно пропустить. [onDone] — и после
/// подключения, и после «Позже».
class HealthOnboardingScreen extends StatelessWidget {
  const HealthOnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  Future<void> _connect(BuildContext context) async {
    if (await context.read<HealthCubit>().connect()) onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (a, b) => a.noticeCount != b.noticeCount,
      listener: (context, state) => switch (state.failure) {
        final failure? => AppSnackBar.showError(context, failure.message(l10n)),
        null => null,
      },
      builder: (context, state) {
        final busy = state.action != null;
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl * 2,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.healthOfferTitle(HealthPlatform.name(context, l10n)),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const HealthOffer(),
                ],
              ),
            ),
          ),
          bottomNavigationBar: PinnedActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: l10n.healthConnectAction,
                  variant: AppButtonVariant.primary,
                  isLoading: busy,
                  onPressed: busy ? null : () => _connect(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.healthLaterAction,
                  variant: AppButtonVariant.text,
                  onPressed: busy ? null : onDone,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
