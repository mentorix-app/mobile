import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Верх профиля клиента (S-25): крупный аватар с индикатором редактирования, имя
/// (нажимается — изменение имени), почта и подпись о видимости для тренеров.
/// Фото берётся из `avatar_url` в `/auth/me`.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.avatarUrl = '',
    this.avatarEnabled = true,
    this.onEditName,
    this.showVisibilityHint = true,
  });

  /// Имя как есть; пустое — «Не указано».
  final String name;
  final String email;
  final String avatarUrl;
  final bool avatarEnabled;
  final VoidCallback? onEditName;
  final bool showVisibilityHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final shownName = name.trim().isEmpty ? l10n.profileValueEmpty : name;
    final muted = textTheme.bodySmall?.copyWith(color: tokens.mutedForeground);

    return Column(
      children: [
        ProfileAvatar(name: name, avatarUrl: avatarUrl, enabled: avatarEnabled),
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
                      style: textTheme.headlineMedium,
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
        if (email.isNotEmpty)
          Text(email, style: muted, textAlign: TextAlign.center),
        if (showVisibilityHint) ...[
          const SizedBox(height: AppSpacing.sm),
          // Иконка — в самом тексте: при переносе она остаётся у первой
          // строки, а не уезжает к краю экрана.
          Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                    child: Icon(
                      Icons.group_outlined,
                      size: AppDimens.iconXs,
                      color: tokens.mutedForeground,
                    ),
                  ),
                ),
                TextSpan(text: l10n.profileAvatarVisibility),
              ],
            ),
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
      ],
    );
  }
}
