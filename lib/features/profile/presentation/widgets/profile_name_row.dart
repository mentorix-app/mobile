import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка «Имя» в профиле: нажимается и открывает экран изменения имени. Справа
/// значок карандаша; для читалок — «Изменить имя».
class ProfileNameRow extends StatelessWidget {
  const ProfileNameRow({super.key, required this.value, required this.onTap});

  final String value;

  /// `null` — строка неактивна (идёт удаление аккаунта).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      hint: l10n.profileNameEditAction,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppDimens.rowHeight),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileNameLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(value, style: textTheme.bodyLarge),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(Icons.edit_outlined, size: AppDimens.iconLg, color: tokens.mutedForeground),
            ],
          ),
        ),
      ),
    );
  }
}
