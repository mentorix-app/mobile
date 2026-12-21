import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/widgets/app_user_avatar.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/auth/presentation/auth_failure_message.dart';
import 'package:mentorix_app/features/profile/domain/entities/avatar_source.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/avatar_actions_sheet.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.enabled,
  });

  final String name;
  final String avatarUrl;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    final cubit = context.read<AvatarCubit>();
    final l10n = AppLocalizations.of(context);
    final action = await AvatarActionsSheet.show(
      context,
      hasPhoto: avatarUrl.isNotEmpty,
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case AvatarAction.gallery:
        await cubit.choose(
          AvatarSource.gallery,
          cropTitle: l10n.profileAvatarCrop,
        );
      case AvatarAction.camera:
        await cubit.choose(
          AvatarSource.camera,
          cropTitle: l10n.profileAvatarCrop,
        );
      case AvatarAction.remove:
        await cubit.remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AvatarCubit, AvatarState>(
      listener: (context, state) => switch (state) {
        AvatarFailed(:final failure) => AppSnackBar.showError(
          context,
          failure.message(l10n),
        ),
        _ => null,
      },
      builder: (context, state) => Semantics(
        button: true,
        label: l10n.profileAvatarEdit,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled && state is! AvatarBusy ? () => _open(context) : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppUserAvatar(
                name: name,
                avatarUrl: avatarUrl,
                size: AppDimens.avatarLg,
                ring: true,
              ),
              if (state is AvatarBusy)
                const Positioned.fill(
                  child: CircularProgressIndicator(
                    strokeWidth: AppDimens.borderThick,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
