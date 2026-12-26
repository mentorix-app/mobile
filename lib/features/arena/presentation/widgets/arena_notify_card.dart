import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_notify_offer.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_notify_action.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-31: «Сообщить, если тебя обгонят?» под раскрытием места. Появляется, когда
/// есть что предложить, и уходит, когда предложение выполнено.
class ArenaNotifyCard extends StatefulWidget {
  const ArenaNotifyCard({
    super.key,
    required this.load,
    required this.onEnable,
  });

  final Future<ArenaNotifyOffer?> Function() load;
  final Future<void> Function(ArenaNotifyOffer offer) onEnable;

  @override
  State<ArenaNotifyCard> createState() => _ArenaNotifyCardState();
}

class _ArenaNotifyCardState extends State<ArenaNotifyCard> {
  final _offer = ValueNotifier<ArenaNotifyOffer?>(null);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _offer.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final offer = await widget.load();
    if (mounted) _offer.value = offer;
  }

  Future<void> _enable(ArenaNotifyOffer offer) async {
    await widget.onEnable(offer);
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;

    final media = MediaQuery.of(context);
    // Рядом с кнопкой тексту на узком экране или с крупным шрифтом тесно.
    final stacked =
        media.size.width < AppDimens.compactWidth ||
        media.textScaler.scale(1) > 1.2;

    return ValueListenableBuilder<ArenaNotifyOffer?>(
      valueListenable: _offer,
      builder: (context, offer, _) => offer == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: ext.brand.sky.withValues(
                                alpha: AppOpacity.soft,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadii.component,
                              ),
                            ),
                            child: SizedBox.square(
                              dimension: AppDimens.iconSpinner,
                              child: Icon(
                                Icons.notifications_outlined,
                                size: AppDimens.iconLg,
                                color: ext.brand.skyText,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.arenaNotifyTitle,
                                  style: text.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  switch (offer) {
                                    ArenaNotifyOffer.push =>
                                      l10n.arenaNotifyPushHint,
                                    ArenaNotifyOffer.telegram =>
                                      l10n.arenaNotifyTelegramHint,
                                  },
                                  style: text.bodySmall?.copyWith(
                                    color: ext.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!stacked) ...[
                            const SizedBox(width: AppSpacing.sm),
                            ArenaNotifyAction(
                              offer: offer,
                              onPressed: () => _enable(offer),
                            ),
                          ],
                        ],
                      ),
                      if (stacked) ...[
                        const SizedBox(height: AppSpacing.md),
                        ArenaNotifyAction(
                          offer: offer,
                          expand: true,
                          onPressed: () => _enable(offer),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
