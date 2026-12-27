import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/auth/presentation/auth_failure_message.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/invite_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/invite_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Третий шаг: ссылка или код приглашения тренера. Строка уходит на сервер
/// как есть — он принимает токен, `inv_<токен>` и ссылку целиком.
///
/// Раскладка прижата к верху, а не центрирована: клавиатура и индикатор
/// загрузки не двигают поле и кнопки.
class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    // В онбординге это корневой экран, а из вкладок он открывается поверх них.
    final showBack = ModalRoute.of(context)?.canPop ?? false;

    return BlocConsumer<InviteCubit, InviteState>(
      listener: (context, state) => switch (state) {
        InviteAccepted(:final acceptance) => _onAccepted(
          context,
          l10n,
          acceptance.trainerDisplayName,
        ),
        InviteSkipped() => context.go(RouteNames.home),
        InviteFailed(:final failure) => AppSnackBar.showError(
          context,
          failure.message(l10n),
        ),
        _ => null,
      },
      builder: (context, state) {
        final busy = state is InviteInProgress;

        return Scaffold(
          appBar: showBack
              ? AppBar(leading: const AppBackButton())
              : null,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                showBack ? AppSpacing.sm : AppSpacing.xl * 2,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppDimens.contentMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.inviteTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.inviteBody,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _controller,
                        enabled: !busy,
                        autocorrect: false,
                        enableSuggestions: false,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(hintText: l10n.inviteHint),
                        onSubmitted: (_) => _submit(context),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) => AppButton(
                          label: l10n.inviteAcceptAction,
                          variant: AppButtonVariant.primary,
                          onPressed: busy || value.text.trim().isEmpty
                              ? null
                              : () => _submit(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: l10n.inviteSkipAction,
                        variant: AppButtonVariant.text,
                        onPressed: busy
                            ? null
                            : () => context.read<InviteCubit>().skip(),
                      ),
                      // Место под индикатор есть всегда: загрузка ничего не
                      // двигает.
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        height: AppSpacing.xs,
                        child: busy ? const LinearProgressIndicator() : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context) {
    final input = _controller.text.trim();
    if (input.isEmpty) return;
    context.read<InviteCubit>().accept(input);
  }

  void _onAccepted(
    BuildContext context,
    AppLocalizations l10n,
    String trainerName,
  ) {
    AppSnackBar.showSuccess(
      context,
      trainerName.isEmpty
          ? l10n.inviteAcceptedNoName
          : l10n.inviteAccepted(trainerName),
    );
    // На список тренеров: там видна карточка нового тренера (и после
    // онбординга, и из «Добавить тренера по коду»).
    context.go(RouteNames.trainers);
  }
}
