import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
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
        AppButton(
          label: l10n.logoutAction,
          height: AppDimens.buttonHeightMd,
          onPressed: busy ? null : onLogout,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.deleteAccountAction,
          height: AppDimens.buttonHeightMd,
          foregroundColor: tokens.destructive,
          onPressed: busy ? null : onDelete,
        ),
        SizedBox(
          height: AppSpacing.xs,
          child: busy ? const LinearProgressIndicator() : null,
        ),
      ],
    );
  }
}
