import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/block_params.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Шапка группового блока (S-11): чип типа слева, параметры справа через « · »,
/// например «Суперсет» и «4 раунда» или «Интервалы» и «8 раундов · работа 0:40 /
/// отдых 0:20». [leading] — чипы перед типом («🏆 Арена»). Длинная строка
/// параметров переносится.
class BlockHeader extends StatelessWidget {
  const BlockHeader({super.key, required this.block, this.leading = const []});

  final ProgramBlock block;
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final params = blockParams(l10n, block).join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [...leading, ProgramTag(label: block.type.label(l10n))],
          ),
        ),
        if (params.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              params,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.themeExt.mutedForeground,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
