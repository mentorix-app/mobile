import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_segments.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Язык»: Системный / Русский / English тем же переключателем, что и тема.
/// Русский и English подписаны на своих языках всегда.
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsSection(
      title: l10n.settingsSectionLanguage,
      child: BlocBuilder<LocaleCubit, Locale?>(
        builder: (context, selected) => Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SettingsSegments<String>(
              options: [
                (l10n.languageSystem, ''),
                (l10n.languageRussian, 'ru'),
                (l10n.languageEnglish, 'en'),
              ],
              selected: selected?.languageCode == 'ru' || selected?.languageCode == 'en'
                  ? selected!.languageCode
                  : '',
              onChanged: (code) => context.read<LocaleCubit>().select(
                code.isEmpty ? null : Locale(code),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
