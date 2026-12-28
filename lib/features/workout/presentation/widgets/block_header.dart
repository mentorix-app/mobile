import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/block_params.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_type_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Шапка группового блока (S-11): чип типа слева (цветом типа, `BlockTypeTag`),
/// параметры справа через « · », например «Суперсет» и «4 раунда» или
/// «Интервалы» и «8 раундов · работа 0:40 / отдых 0:20». [leading] — чипы перед
/// типом («🏆 Арена»). Не помещаются рядом — параметры целиком уходят на строку
/// ниже.
class BlockHeader extends StatelessWidget {
  const BlockHeader({super.key, required this.block, this.leading = const []});

  final ProgramBlock block;
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final params = blockParams(l10n, block).join(' · ');

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ...leading,
              BlockTypeTag(type: block.type, label: block.type.label(l10n)),
            ],
          ),
          if (params.isNotEmpty)
            Text(
              params,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.themeExt.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}
