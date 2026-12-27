import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_round_icon_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Шапка S-13: ✕, название блока с режимом и параметры, звук вкл/выкл.
class TimerHeader extends StatelessWidget {
  const TimerHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.muted,
    required this.onClose,
    required this.onToggleMute,
  });

  final String title;
  final String subtitle;
  final bool muted;
  final VoidCallback onClose;
  final VoidCallback onToggleMute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final ext = context.themeExt;
    return Row(
      children: [
        AppRoundIconButton(
          icon: Icons.close,
          color: ext.foreground,
          iconSize: 20,
          semanticLabel: l10n.timerClose,
          onPressed: onClose,
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: ext.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
        AppRoundIconButton(
          icon: muted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
          color: ext.foreground,
          iconSize: 20,
          semanticLabel: muted ? l10n.timerSoundOff : l10n.timerSoundOn,
          onPressed: onToggleMute,
        ),
      ],
    );
  }
}
