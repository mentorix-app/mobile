import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_accent_glass_button.dart';
import 'package:mentorix_app/generated/assets.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-30 «Обновите приложение»: вместо приложения, если версия ниже
/// `min_supported_version` из `GET /app/config` (MOB-8.2). Пройти дальше
/// нельзя — в этом и смысл. К конфигу пока не подключён: показывать его
/// будет гейт над роутером, когда появится BE-8.1. Структура — как
/// `UpdateRequiredView` в Addicted Gym, оформление — токены Mentorix.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({
    super.key,
    required this.onUpdate,
    this.isIos = true,
  });

  /// Открыть страницу приложения в сторе (`ExternalLinkLauncher`).
  final VoidCallback onUpdate;

  /// Подпись кнопки: App Store или Google Play.
  final bool isIos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.xl3),
                    child: SvgPicture.asset(
                      Assets.iconsMiniLogo,
                      width: AppDimens.illustration,
                      height: AppDimens.illustration,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.shellUpdateTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.shellUpdateBody,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedForeground,
                  ),
                ),
                const Spacer(),
                AppAccentGlassButton(
                  label: isIos
                      ? l10n.shellUpdateOpenAppStore
                      : l10n.shellUpdateOpenGooglePlay,
                  onPressed: onUpdate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
