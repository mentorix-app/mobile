import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/block_params.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Шапка группового блока: тип и параметры через « · », например «Суперсет · 4
/// раунда» или «Интервалы · 8 раундов · работа 0:40 / отдых 0:20». Без
/// параметров — только тип. Длинная строка переносится.
class BlockHeader extends StatelessWidget {
  const BlockHeader({super.key, required this.block});

  final ProgramBlock block;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Text(
      [block.type.label(l10n), ...blockParams(l10n, block)].join(' · '),
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: context.themeExt.mutedForeground,
      ),
    );
  }
}
