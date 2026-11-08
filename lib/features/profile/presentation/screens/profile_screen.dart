import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/debug_logs_entry.dart';
import 'package:mentorix_app/core/widgets/debug_samples_entry.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/account_deletion_notice.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_name_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_settings_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_telegram_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Имя, почта, Telegram, выход и удаление аккаунта. Кнопки стоят выше сообщения об
/// ошибке: оно появляется ниже и ничего не сдвигает.
///
/// Два места: корень вкладки «Профиль» клиента (со строкой «Настройки», без
/// «назад») и профиль тренера или администратора вне оболочки ([account]: свои
/// пути, «назад» от `AppBar`, настройки открываются значком на экране-заглушке).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.account = false});

  /// Профиль тренера или администратора: пути `/account/...`, без панели.
  final bool account;

  Future<void> _confirmAndDelete(BuildContext context) async {
    final cubit = context.read<AccountDeletionCubit>();

    final confirmed = await DeleteAccountDialog.show(context);
    if (!confirmed) return;

    // Отклик не ждём: удаление не должно зависеть от платформенного канала.
    unawaited(HapticFeedback.mediumImpact());
    await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<AccountDeletionCubit, AccountDeletionState>(
      builder: (context, deletion) {
        final busy = deletion is AccountDeletionInProgress;

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            // Долгое нажатие на заголовок открывает логи, иконка справа —
            // образцы ответов API для docs/samples (оба только в debug).
            appBar: AppBar(
              title: DebugLogsEntry(child: Text(l10n.profileTitle)),
              actions: const [DebugSamplesEntry()],
            ),
            body: SafeArea(
              // Нижний отступ даёт `SliverBottomBarInset`: прокрутка уходит под
              // панель вкладки (вне оболочки это обычное нижнее поле).
              bottom: false,
              // Прокручивается: на малом экране или с крупным шрифтом строка
              // Telegram и сообщение об ошибке удаления не помещаются.
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BlocBuilder<SessionCubit, SessionState>(
                                builder: (context, session) {
                                  final profile =
                                      session is SessionAuthenticated
                                      ? session.profile
                                      : null;

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ProfileNameRow(
                                        value: _valueOrEmpty(
                                          profile?.name,
                                          l10n.profileValueEmpty,
                                        ),
                                        onTap: busy || profile == null
                                            ? null
                                            : () => context.push(
                                                account
                                                    ? RouteNames.accountName
                                                    : RouteNames.profileName,
                                              ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      ProfileInfoRow(
                                        label: l10n.profileEmailLabel,
                                        value: _valueOrEmpty(
                                          profile?.email,
                                          l10n.profileValueEmpty,
                                        ),
                                      ),
                                      if (profile != null) ...[
                                        const SizedBox(height: AppSpacing.lg),
                                        ProfileTelegramRow(
                                          linked: profile.telegramLinked,
                                          onLink: busy
                                              ? null
                                              : () => context.push(
                                                  account
                                                      ? RouteNames.accountTelegram
                                                      : RouteNames.profileTelegram,
                                                ),
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                              if (!account) ...[
                                const SizedBox(height: AppSpacing.lg),
                                ProfileSettingsRow(
                                  onTap: busy
                                      ? null
                                      : () => context.push(RouteNames.settings),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              OutlinedButton(
                                onPressed: busy
                                    ? null
                                    : () =>
                                          context.read<SessionCubit>().logout(),
                                child: Text(l10n.logoutAction),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: context.themeExt.destructive,
                                  side: BorderSide(
                                    color: context.themeExt.destructive,
                                  ),
                                ),
                                onPressed: busy
                                    ? null
                                    : () => _confirmAndDelete(context),
                                child: Text(l10n.deleteAccountAction),
                              ),
                              SizedBox(
                                height: AppSpacing.xs,
                                child: busy
                                    ? const LinearProgressIndicator()
                                    : null,
                              ),
                              if (deletion is AccountDeletionFailed) ...[
                                const SizedBox(height: AppSpacing.lg),
                                AccountDeletionNotice(
                                  state: deletion,
                                  onRetry: () => context
                                      .read<AccountDeletionCubit>()
                                      .delete(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverBottomBarInset(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _valueOrEmpty(String? value, String placeholder) =>
      value == null || value.isEmpty ? placeholder : value;
}
