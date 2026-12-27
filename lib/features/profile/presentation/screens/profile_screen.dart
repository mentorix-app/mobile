import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/widgets/app_size_transition.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_sliver_header.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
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
import 'package:mentorix_app/features/profile/presentation/widgets/logout_dialog.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_actions.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_details.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_overview.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Имя, почта, Telegram, выход и удаление аккаунта. «Выйти» и «Удалить аккаунт» —
/// последняя группа строк, сообщение об ошибке удаления — над ней.
///
/// Два места: корень вкладки «Профиль» клиента (со строкой «Настройки», без
/// «назад») и профиль тренера или администратора вне оболочки ([account]: свои
/// пути, своя кнопка «назад», настройки открываются значком на экране-заглушке).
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

  Future<void> _confirmAndLogout(BuildContext context) async {
    final session = context.read<SessionCubit>();
    if (await LogoutDialog.show(context)) await session.logout();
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
            body: SafeArea(
              top: false,
              // Нижний отступ — в самом содержимом (`AppBottomBarInset`): последние
              // строки стоят над панелью вкладки, а не под ней.
              bottom: false,
              child: CustomScrollView(
                // Пружинит и на Android: шапка тянется вниз вслед за пальцем.
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // Клиент — S-25 (сворачиваемый аватар и сгруппированный список);
                  // тренер и администратор — короткий профиль. Долгое нажатие на
                  // имя или заголовок открывает логи, иконка справа — образцы
                  // ответов API для docs/samples (оба только в debug).
                  if (account)
                    LargeTitleSliverAppBar(
                      title: l10n.profileTitle,
                      leading: const AppBackButton(
                        fallbackLocation: RouteNames.home,
                      ),
                      trailing: const DebugSamplesEntry(),
                      titleWrapper: (title) => DebugLogsEntry(child: title),
                    )
                  else
                    ProfileSliverHeader(busy: busy),
                  SliverLayoutBuilder(
                    builder: (context, constraints) => SliverToBoxAdapter(
                      child: ConstrainedBox(
                        // Не ниже экрана под свёрнутой шапкой: иначе на большом
                        // телефоне прокручивать нечего, и аватар не уходит.
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.viewportMainAxisExtent -
                              LargeTitleSliverAppBar.collapsedExtent(context),
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppDimens.contentMaxWidth,
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.sm,
                                AppSpacing.lg,
                                AppBottomBarInset.of(context),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (account)
                                    ProfileDetails(account: true, busy: busy)
                                  else
                                    ProfileOverview(
                                      busy: busy,
                                      showHealth: showHealth,
                                      healthConnected: healthConnected,
                                    ),
                                  const SizedBox(height: AppSpacing.lg),
                                  // Причина, по которой аккаунт не удалён:
                                  // появляется над строками и плавно их сдвигает.
                                  AppSizeTransition(
                                    child: deletion is AccountDeletionFailed
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: AppSpacing.lg,
                                            ),
                                            child: AccountDeletionNotice(
                                              state: deletion,
                                              onRetry: () => context
                                                  .read<AccountDeletionCubit>()
                                                  .delete(),
                                            ),
                                          )
                                        : const SizedBox(width: double.infinity),
                                  ),
                                  ProfileActions(
                                    busy: busy,
                                    onLogout: () => _confirmAndLogout(context),
                                    onDelete: () => _confirmAndDelete(context),
                                  ),
                                ],
                              ),
                            ),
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
