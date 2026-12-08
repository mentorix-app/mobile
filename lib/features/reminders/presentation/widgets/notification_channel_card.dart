import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_channel.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Откуда приходят уведомления (MOB-3.3). iOS: «Push»; push запрещены —
/// «В Telegram» или «Никуда» и «Включить push» в настройки iPhone. Android:
/// «В Telegram» или «Привяжите Telegram».
class NotificationChannelCard extends StatelessWidget {
  const NotificationChannelCard({
    super.key,
    required this.isIos,
    required this.channel,
  });

  /// Системные настройки приложения на iOS (`openSettingsURLString`).
  static final appSettingsUri = Uri.parse('app-settings:');

  final bool isIos;
  final NotificationChannel? channel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final channel = this.channel;
    if (channel == null) return const SkeletonBox(height: 88);

    final title = switch (channel) {
      NotificationChannel.push => l10n.remindersChannelPush,
      NotificationChannel.telegram => l10n.remindersChannelTelegram,
      NotificationChannel.none =>
        isIos ? l10n.remindersChannelNone : l10n.remindersChannelAndroidNone,
    };
    final pushOff = isIos && channel != NotificationChannel.push;
    final (String, VoidCallback)? action = switch (channel) {
      NotificationChannel.push => null,
      _ when isIos => (
        l10n.remindersChannelEnablePush,
        () => GetIt.I<ExternalLinkLauncher>().open(appSettingsUri),
      ),
      NotificationChannel.none => (
        l10n.remindersChannelLinkTelegram,
        () => context.push(RouteNames.profileTelegram),
      ),
      NotificationChannel.telegram => null,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.remindersChannelLabel,
              style: textTheme.labelMedium?.copyWith(
                color: tokens.mutedForeground,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(title, style: textTheme.titleMedium),
            if (pushOff)
              Text(
                l10n.remindersChannelPushOff,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.mutedForeground,
                ),
              ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              GlassButton.custom(
                onTap: action.$2,
                label: action.$1,
                height: 44,
                shape: const LiquidRoundedSuperellipse(borderRadius: 22),
                useOwnLayer: true,
                quality: GlassQuality.premium,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      action.$1,
                      style: textTheme.labelLarge?.copyWith(
                        color: tokens.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
