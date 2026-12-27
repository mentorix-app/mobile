import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка «Настройки» во вкладке «Профиль»: ведёт к теме и языку. Без стрелки;
/// высота не меньше 48, нажимается вся строка.
class ProfileSettingsRow extends StatelessWidget {
  const ProfileSettingsRow({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppDimens.rowHeight),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settingsOpenAction,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
