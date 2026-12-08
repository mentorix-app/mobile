import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_user_avatar.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Верх профиля клиента (S-25): аватар с обводкой `arena-gradient`, имя
/// (нажимается — изменение имени), почта и подпись о видимости в Арене
/// (MOB-4.2). Фото пока только инициалы: `avatar_url` в `/auth/me` — BE-4.4.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.onEditName,
    this.showArenaHint = true,
  });

  /// Имя как есть; пустое — «Не указано».
  final String name;
  final String email;
  final VoidCallback? onEditName;
  final bool showArenaHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final shownName = name.trim().isEmpty ? l10n.profileValueEmpty : name;
    final muted = textTheme.bodySmall?.copyWith(color: tokens.mutedForeground);

    return Column(
      children: [
        AppUserAvatar(name: name, size: AppDimens.avatarLg, ring: true),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          button: onEditName != null,
          hint: l10n.profileNameEditAction,
          child: InkWell(
            onTap: onEditName,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      shownName,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  if (onEditName != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.edit_outlined,
                      size: AppDimens.iconMd,
                      color: tokens.mutedForeground,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (email.isNotEmpty) Text(email, style: muted),
        if (showArenaHint) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group_outlined, size: AppDimens.iconXs, color: tokens.mutedForeground),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.profileArenaVisibility,
                  textAlign: TextAlign.center,
                  style: muted,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
