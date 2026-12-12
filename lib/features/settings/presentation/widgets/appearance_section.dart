import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/theme_mode_segments.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/theme_preview.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Оформление»: переключатель темы и превью.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsSection(
      title: l10n.settingsSectionAppearance,
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                ThemeModeSegments(
                  selected: mode,
                  onChanged: context.read<ThemeCubit>().setThemeMode,
                ),
                const SizedBox(height: AppSpacing.lg),
                ThemePreview(mode: mode),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
