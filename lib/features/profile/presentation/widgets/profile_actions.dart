import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Выйти» и «Удалить аккаунт» — последняя группа строк профиля. Индикатор
/// удаления — под ней, его место есть всегда.
class ProfileActions extends StatelessWidget {
  const ProfileActions({
    super.key,
    required this.busy,
    required this.onLogout,
    required this.onDelete,
  });

  /// Идёт удаление аккаунта: кнопки неактивны, виден индикатор.
  final bool busy;
  final VoidCallback onLogout;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppMenuGroup(
          children: [
            AppMenuItem(
              icon: Icons.logout_rounded,
              label: l10n.logoutAction,
              onTap: busy ? null : onLogout,
              showChevron: false,
            ),
            AppMenuItem(
              icon: Icons.delete_outline_rounded,
              label: l10n.deleteAccountAction,
              destructive: true,
              onTap: busy ? null : onDelete,
            ),
          ],
        ),
        SizedBox(
          height: AppSpacing.xs,
          child: busy ? const LinearProgressIndicator() : null,
        ),
      ],
    );
  }
}
