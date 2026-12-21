import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Добавить тренера по коду» под списком тренеров S-09: ведёт на ввод
/// приглашения.
class AddTrainerButton extends StatelessWidget {
  const AddTrainerButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: Text(l10n.trainersAddByCode),
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.mutedForeground,
        minimumSize: const Size.fromHeight(48),
        side: BorderSide(color: tokens.border, width: AppDimens.borderEmphasis),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.component),
        ),
      ),
    );
  }
}
