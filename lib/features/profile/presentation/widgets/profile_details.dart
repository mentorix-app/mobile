import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_name_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_settings_row.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_telegram_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Верх экрана профиля: имя (нажимается), почта, Telegram и — во вкладке клиента —
/// строка «Настройки». [busy] — идёт удаление аккаунта: нажатия отключены.
/// [account] — профиль тренера или администратора вне оболочки: свои пути.
class ProfileDetails extends StatelessWidget {
  const ProfileDetails({super.key, required this.account, required this.busy});

  final bool account;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, session) {
        final profile = session is SessionAuthenticated
            ? session.profile
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileNameRow(
              value: _valueOrEmpty(profile?.name, l10n.profileValueEmpty),
              onTap: busy || profile == null
                  ? null
                  : () => context.push(
                      account ? RouteNames.accountName : RouteNames.profileName,
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ProfileInfoRow(
              label: l10n.profileEmailLabel,
              value: _valueOrEmpty(profile?.email, l10n.profileValueEmpty),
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
            if (!account) ...[
              const SizedBox(height: AppSpacing.lg),
              ProfileSettingsRow(
                onTap: busy ? null : () => context.push(RouteNames.settings),
              ),
            ],
          ],
        );
      },
    );
  }

  static String _valueOrEmpty(String? value, String placeholder) =>
      value == null || value.isEmpty ? placeholder : value;
}
