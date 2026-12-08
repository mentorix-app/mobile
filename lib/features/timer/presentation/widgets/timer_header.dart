import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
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
        GlassIconButton(
          semanticLabel: l10n.timerClose,
          useOwnLayer: true,
          quality: GlassQuality.premium,
          onPressed: onClose,
          icon: Icon(Icons.close, color: ext.foreground, size: 20),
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
        GlassIconButton(
          semanticLabel: muted ? l10n.timerSoundOff : l10n.timerSoundOn,
          useOwnLayer: true,
          quality: GlassQuality.premium,
          onPressed: onToggleMute,
          icon: Icon(
            muted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
            color: ext.foreground,
            size: 20,
          ),
        ),
      ],
    );
  }
}
