import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Добавить тренера по коду» под списком тренеров S-09: ведёт на ввод
/// приглашения.
class AddTrainerButton extends StatelessWidget {
  const AddTrainerButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppButton(
      label: l10n.trainersAddByCode,
      icon: const Icon(Icons.add_rounded),
      onPressed: onPressed,
    );
  }
}
