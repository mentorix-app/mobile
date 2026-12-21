import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

enum AvatarAction { gallery, camera, remove }

class AvatarActionsSheet extends StatelessWidget {
  const AvatarActionsSheet({super.key, required this.hasPhoto});

  final bool hasPhoto;

  static Future<AvatarAction?> show(
    BuildContext context, {
    required bool hasPhoto,
  }) => showModalBottomSheet<AvatarAction>(
    context: context,
    useRootNavigator: true,
    builder: (_) => AvatarActionsSheet(hasPhoto: hasPhoto),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppMenuItem(
            label: l10n.profileAvatarGallery,
            icon: Icons.photo_library_outlined,
            showChevron: false,
            onTap: () => Navigator.pop(context, AvatarAction.gallery),
          ),
          AppMenuItem(
            label: l10n.profileAvatarCamera,
            icon: Icons.camera_alt_outlined,
            showChevron: false,
            onTap: () => Navigator.pop(context, AvatarAction.camera),
          ),
          if (hasPhoto)
            AppMenuItem(
              label: l10n.profileAvatarRemove,
              icon: Icons.delete_outline,
              destructive: true,
              showChevron: false,
              onTap: () => Navigator.pop(context, AvatarAction.remove),
            ),
        ],
      ),
    );
  }
}
