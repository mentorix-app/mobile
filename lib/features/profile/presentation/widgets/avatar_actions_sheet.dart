import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_action_sheet.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

enum AvatarAction { gallery, camera, remove }

/// Выбор действия с фото профиля — общий лист [AppActionSheet].
abstract final class AvatarActionsSheet {
  static Future<AvatarAction?> show(
    BuildContext context, {
    required bool hasPhoto,
  }) {
    final l10n = AppLocalizations.of(context);

    return AppActionSheet.show<AvatarAction>(
      context,
      title: l10n.profileAvatarEdit,
      actions: [
        (
          label: l10n.profileAvatarGallery,
          value: AvatarAction.gallery,
          icon: Icons.photo_library_outlined,
          destructive: false,
        ),
        (
          label: l10n.profileAvatarCamera,
          value: AvatarAction.camera,
          icon: Icons.camera_alt_outlined,
          destructive: false,
        ),
        if (hasPhoto)
          (
            label: l10n.profileAvatarRemove,
            value: AvatarAction.remove,
            icon: Icons.delete_outline,
            destructive: true,
          ),
      ],
    );
  }
}
