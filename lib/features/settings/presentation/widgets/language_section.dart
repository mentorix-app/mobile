import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_check.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Язык»: Системный / Русский / English, у выбранного галочка. Русский и
/// English подписаны на своих языках всегда.
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LocaleCubit>();

    return SettingsSection(
      title: l10n.settingsSectionLanguage,
      child: BlocBuilder<LocaleCubit, Locale?>(
        builder: (context, selected) {
          final options = <(String, Locale?, bool)>[
            (l10n.languageSystem, null, selected == null),
            (
              l10n.languageRussian,
              const Locale('ru'),
              selected?.languageCode == 'ru',
            ),
            (
              l10n.languageEnglish,
              const Locale('en'),
              selected?.languageCode == 'en',
            ),
          ];

          return AppMenuGroup(
            children: [
              for (final (label, locale, isSelected) in options)
                SettingsCheckRow(
                  label: label,
                  selected: isSelected,
                  onTap: () => cubit.select(locale),
                ),
            ],
          );
        },
      ),
    );
  }
}
