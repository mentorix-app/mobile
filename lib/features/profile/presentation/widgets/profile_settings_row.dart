import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка «Настройки» во вкладке «Профиль»: ведёт к теме и языку. Высота не меньше
/// 48, нажимается вся строка.
class ProfileSettingsRow extends StatelessWidget {
  const ProfileSettingsRow({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.settingsOpenAction,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: context.themeExt.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
