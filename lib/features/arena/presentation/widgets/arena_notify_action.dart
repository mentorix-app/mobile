import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_notify_offer.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Кнопка карточки S-31: «Включить» push или «Привязать» Telegram.
class ArenaNotifyAction extends StatelessWidget {
  const ArenaNotifyAction({
    super.key,
    required this.offer,
    required this.onPressed,
    this.expand = false,
  });

  final ArenaNotifyOffer offer;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppButton(
      label: switch (offer) {
        ArenaNotifyOffer.push => l10n.arenaNotifyPushAction,
        ArenaNotifyOffer.telegram => l10n.arenaNotifyTelegramAction,
      },
      variant: AppButtonVariant.primary,
      height: AppButton.compactHeight,
      expand: expand,
      onPressed: onPressed,
    );
  }
}
