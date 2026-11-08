import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Выйти» и «Удалить аккаунт» внизу экрана профиля. Индикатор удаления — под
/// кнопками, его место есть всегда. Сообщение об ошибке удаления лежит отдельным
/// блоком выше (`AccountDeletionNotice` на экране), поэтому кнопки при его
/// появлении остаются на месте.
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
    final tokens = context.themeExt;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton(
          onPressed: busy ? null : onLogout,
          child: Text(l10n.logoutAction),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: tokens.destructive,
            side: BorderSide(color: tokens.destructive),
          ),
          onPressed: busy ? null : onDelete,
          child: Text(l10n.deleteAccountAction),
        ),
        SizedBox(
          height: AppSpacing.xs,
          child: busy ? const LinearProgressIndicator() : null,
        ),
      ],
    );
  }
}
