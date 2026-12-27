import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Плашка S-21: кто из тренеров видит данные и переход к переключателям S-26.
/// Пока список не загружен или тренеров нет, её нет.
class HealthVisibilityCard extends StatelessWidget {
  const HealthVisibilityCard({super.key, required this.onChange});

  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<HealthSharingCubit, HealthSharingState>(
      builder: (context, state) {
        if (state is! HealthSharingLoaded || state.trainers.isEmpty) {
          return const SizedBox.shrink();
        }
        final names = [
          for (final trainer in state.trainers)
            if (trainer.sharesHealth)
              trainer.trainerDisplayName.trim().isEmpty
                  ? l10n.trainerDefaultName
                  : trainer.trainerDisplayName.trim(),
        ];

        return Card(
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: onChange,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(
                      names.isEmpty
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: tokens.mutedForeground,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        names.isEmpty
                            ? l10n.healthVisibleToNobody
                            : l10n.healthVisibleTo(
                                names.length,
                                names.join(', '),
                              ),
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.healthVisibleChange,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.brand.skyText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
