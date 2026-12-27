import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_switch.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_user_avatar.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

class HealthSharingRow extends StatelessWidget {
  const HealthSharingRow({
    super.key,
    required this.trainer,
    required this.onChanged,
  });
  final LinkedTrainer trainer;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = trainer.trainerDisplayName.trim().isEmpty
        ? l10n.trainerDefaultName
        : trainer.trainerDisplayName;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        title: Text(name),
        leading: AppUserAvatar(name: name, avatarUrl: trainer.avatarUrl),
        trailing: AppSwitch(
          value: trainer.sharesHealth,
          onChanged: onChanged,
          semanticLabel: name,
        ),
        onTap: onChanged == null
            ? null
            : () => onChanged!(!trainer.sharesHealth),
      ),
    );
  }
}
