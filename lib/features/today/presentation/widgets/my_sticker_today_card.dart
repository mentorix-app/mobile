import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/big_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_editor_sheet.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Мой стикер · сегодня» (MOB-6.3): только если на сегодня есть стикер; тап —
/// редактор S-22. Без стикера карточки нет — клеится тапом по дню.
class MyStickerTodayCard extends StatelessWidget {
  const MyStickerTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<WeekStripCubit, WeekStripState>(
      buildWhen: (a, b) => a.todaySticker != b.todaySticker,
      builder: (context, state) {
        final sticker = state.todaySticker;
        if (sticker == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Semantics(
            button: true,
            label: '${l10n.todayMyStickerLabel}, ${l10n.stickerA11y(sticker.text)}',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => showStickerEditor(
                context,
                date: state.today,
                existing: sticker,
              ),
              child: BigSticker(
                icon: sticker.icon,
                color: sticker.color,
                caption: l10n.todayMyStickerLabel,
                tiltRadians: -0.02,
                child: Text(sticker.text),
              ),
            ),
          ),
        );
      },
    );
  }
}
