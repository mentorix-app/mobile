import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_header_delegate.dart';

/// Закреплённая шапка профиля клиента с данными сессии. [busy] — идёт удаление
/// аккаунта или загрузка фото: нажатия отключены.
class ProfileSliverHeader extends StatelessWidget {
  const ProfileSliverHeader({super.key, required this.busy});

  final bool busy;

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionCubit, SessionState>(
    builder: (context, session) {
      final profile = session is SessionAuthenticated ? session.profile : null;
      final enabled = !busy && profile != null;

      return SliverPersistentHeader(
        pinned: true,
        delegate: ProfileHeaderDelegate.measured(
          context,
          name: profile?.name ?? '',
          email: profile?.email ?? '',
          avatarUrl: profile?.avatarUrl ?? '',
          avatarEnabled: enabled,
          onEditName: enabled
              ? () => context.push(RouteNames.profileName)
              : null,
        ),
      );
    },
  );
}
