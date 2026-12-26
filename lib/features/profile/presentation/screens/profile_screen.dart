import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_bottom_bar_inset.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/debug_logs_entry.dart';
import 'package:mentorix_app/core/widgets/debug_samples_entry.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/account_deletion_notice.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_actions.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_details.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_overview.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Имя, почта, Telegram, выход и удаление аккаунта. «Выйти» и «Удалить аккаунт»
/// прижаты к низу над панелью; сообщение об ошибке удаления — над ними и кнопки не
/// сдвигает.
///
/// Два места: корень вкладки «Профиль» клиента (со строкой «Настройки», без
/// «назад») и профиль тренера или администратора вне оболочки ([account]: свои
/// пути, «назад» от `AppBar`, настройки открываются значком на экране-заглушке).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.account = false,
    this.showHealth = true,
    this.healthConnected = false,
  });

  /// Профиль тренера или администратора: пути `/account/...`, без панели.
  final bool account;

  /// Строки Health (флаг `health`, C-11). Только во вкладке клиента.
  final bool showHealth;

  /// Health подключён на этом телефоне: подпись строки меню.
  final bool healthConnected;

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
    final avatarBusy = !account && context.watch<AvatarCubit?>()?.state is AvatarBusy;

    return BlocBuilder<AccountDeletionCubit, AccountDeletionState>(
      builder: (context, deletion) {
        final busy = deletion is AccountDeletionInProgress || avatarBusy;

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
              // Нижний отступ — внутри `SliverFillRemaining` (`AppBottomBarInset`):
              // кнопки стоят над панелью вкладки (вне оболочки — над индикатором
              // «домой»), а не под ней.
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
                          // Клиент — S-25 (аватар и сгруппированный список);
                          // тренер и администратор — прежний короткий профиль.
                          child: account
                              ? ProfileDetails(account: true, busy: busy)
                              : ProfileOverview(
                                  busy: busy,
                                  showHealth: showHealth,
                                  healthConnected: healthConnected,
                                ),
                        ),
                      ),
                    ),
                  ),
                  // Причина, по которой аккаунт не удалён: над кнопками, в свободном
                  // месте, поэтому кнопки не сдвигаются.
                  if (deletion case final AccountDeletionFailed failed)
                    SliverToBoxAdapter(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: AccountDeletionNotice(
                              state: failed,
                              onRetry: () => context
                                  .read<AccountDeletionCubit>()
                                  .delete(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // «Выйти» и «Удалить аккаунт» прижаты к низу экрана; если
                  // контента много — идут в конце прокрутки, а не поверх него.
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppBottomBarInset.of(context),
                          ),
                          child: ProfileActions(
                            busy: busy,
                            onLogout: () =>
                                context.read<SessionCubit>().logout(),
                            onDelete: () => _confirmAndDelete(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
