import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/auth/presentation/auth_failure_message.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Как вас зовут?» — одно обязательное поле (`PATCH /auth/me`). Один экран для
/// двух случаев:
///
/// * **после входа** ([editing] `false`): имя пустое, без него дальше не пройти —
///   кнопки «назад» нет; после сохранения роутер ведёт на следующий шаг;
/// * **из профиля** ([editing] `true`): поле заполнено текущим именем, есть
///   «назад»; после сохранения экран закрывается.
///
/// Раскладка прижата к верху: клавиатура и индикатор поле и кнопку не двигают.
class NameScreen extends StatefulWidget {
  const NameScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionCubit>().state;
    final current = widget.editing && session is SessionAuthenticated
        ? session.profile.name
        : '';
    _controller = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<NameCubit, NameState>(
      listener: (context, state) => switch (state) {
        NameSaved() => _onSaved(context),
        NameFailed(:final failure) => AppSnackBar.showError(
          context,
          failure.message(l10n),
        ),
        _ => null,
      },
      builder: (context, state) {
        final saving = state is NameSaving;

        return PopScope(
          canPop: !saving,
          child: Scaffold(
            appBar: widget.editing
                ? AppBar(
                    leading: const AppBackButton(
                      fallbackLocation: RouteNames.profile,
                    ),
                  )
                : null,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  widget.editing ? AppSpacing.lg : AppSpacing.xl * 2,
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
                          widget.editing ? l10n.profileNameLabel : l10n.nameTitle,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextField(
                          controller: _controller,
                          enabled: !saving,
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.name],
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(NameCubit.maxLength),
                          ],
                          decoration: InputDecoration(hintText: l10n.nameHint),
                          onSubmitted: (_) => _submit(context),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _controller,
                          builder: (context, value, _) => AppButton(
                            label: widget.editing
                                ? l10n.nameSaveAction
                                : l10n.continueAction,
                            variant: AppButtonVariant.primary,
                            onPressed: saving || value.text.trim().isEmpty
                                ? null
                                : () => _submit(context),
                          ),
                        ),
                        // Место под индикатор есть всегда: загрузка ничего не
                        // двигает.
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          height: AppSpacing.xs,
                          child: saving ? const LinearProgressIndicator() : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context) =>
      context.read<NameCubit>().save(_controller.text);

  void _onSaved(BuildContext context) {
    if (!widget.editing) {
      // Следующий шаг выбирает редирект роутера (Telegram, приглашение, экран
      // роли): имя в сессии уже обновлено.
      context.go(RouteNames.home);
      return;
    }

    final router = GoRouter.of(context);
    router.canPop() ? router.pop() : router.go(RouteNames.profile);
  }
}
