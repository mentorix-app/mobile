import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_header.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_menu.dart';

/// Верх профиля клиента во вкладке (S-25): шапка с аватаром и сгруппированный
/// список. [busy] — идёт удаление аккаунта: нажатия отключены.
class ProfileOverview extends StatelessWidget {
  const ProfileOverview({
    super.key,
    required this.busy,
    required this.showHealth,
    this.healthConnected = false,
  });

  final bool busy;
  final bool showHealth;
  final bool healthConnected;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;

    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, session) {
        final profile = session is SessionAuthenticated
            ? session.profile
            : null;
        VoidCallback? push(String location) =>
            busy || profile == null ? null : () => context.push(location);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeader(
              name: profile?.name ?? '',
              email: profile?.email ?? '',
              avatarUrl: profile?.avatarUrl ?? '',
              avatarEnabled: !busy && profile != null,
              onEditName: push(RouteNames.profileName),
            ),
            const SizedBox(height: AppSpacing.lg),
            ProfileMenu(
              telegramLinked: profile?.telegramLinked ?? false,
              showHealth: showHealth,
              healthConnected: healthConnected,
              isIos:
                  platform == TargetPlatform.iOS ||
                  platform == TargetPlatform.macOS,
              onHealthSharing: push(RouteNames.profileSharing),
              onNotifications: push(RouteNames.profileNotifications),
              onHealth: push(RouteNames.profileHealth),
              onLinkTelegram: push(RouteNames.profileTelegram),
              onSettings: busy ? null : () => context.push(RouteNames.settings),
            ),
          ],
        );
      },
    );
  }
}
