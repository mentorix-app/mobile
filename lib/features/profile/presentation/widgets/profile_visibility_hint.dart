import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Кто видит имя и фото клиента — под шапкой профиля.
class ProfileVisibilityHint extends StatelessWidget {
  const ProfileVisibilityHint({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.themeExt.mutedForeground;

    // Иконка — в самом тексте: при переносе она остаётся у первой строки, а не
    // уезжает к краю экрана.
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: Icon(
                Icons.group_outlined,
                size: AppDimens.iconXs,
                color: muted,
              ),
            ),
          ),
          TextSpan(text: AppLocalizations.of(context).profileAvatarVisibility),
        ],
      ),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
    );
  }
}
