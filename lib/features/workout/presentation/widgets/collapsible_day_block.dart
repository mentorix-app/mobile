import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_expand_chevron.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/block_params.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_tone.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_body.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_type_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Блок выполненного дня (S-11 «выполнено»): строка с чипом типа, упражнениями
/// через запятую и шевроном. Тап по строке раскрывает блок под ней, ещё один —
/// сворачивает: строка стоит на месте, поворачивается только шеврон. Состояние —
/// [ValueNotifier] здесь же.
class CollapsibleDayBlock extends StatefulWidget {
  const CollapsibleDayBlock({
    super.key,
    required this.block,
    this.onOpenTimer,
    this.onOpenExercise,
  });

  final ProgramBlock block;

  /// «Таймер» у группового блока; у одиночного упражнения кнопки нет.
  final VoidCallback? onOpenTimer;
  final ValueChanged<ProgramExercise>? onOpenExercise;

  @override
  State<CollapsibleDayBlock> createState() => _CollapsibleDayBlockState();
}

class _CollapsibleDayBlockState extends State<CollapsibleDayBlock> {
  final _open = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    _open.value = !_open.value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: tokens.mutedForeground,
    );
    final block = widget.block;
    final title = block.leaderboard?.title ?? '';
    final names = [
      for (final e in block.exercises)
        localizedName(name: e.name, nameRu: e.nameRu, localeName: l10n.localeName),
    ].where((n) => n.isNotEmpty).join(', ');
    final summary = [if (title.isNotEmpty) title, if (names.isNotEmpty) names].join(' · ');
    final params = [
      if (title.isNotEmpty) title,
      if (!block.type.isSingle) ...blockParams(l10n, block),
    ].join(' · ');

    return ValueListenableBuilder<bool>(
      valueListenable: _open,
      builder: (context, open, _) => Card(
        clipBehavior: Clip.antiAlias,
        shape: block.type.cardShape(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: _toggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      BlockTypeTag(
                        type: block.type,
                        label: block.hasLeaderboard
                            ? '🏆 ${block.type.label(l10n)}'
                            : block.type.label(l10n),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        // Раскрыто — упражнения видны ниже, в строке параметры.
                        // Обе подписи в стопке: высота строки одна, шеврон стоит.
                        child: IndexedStack(
                          alignment: AlignmentDirectional.centerStart,
                          index: open ? 1 : 0,
                          children: [
                            for (final text in [summary, params])
                              Text(
                                text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppExpandChevron(expanded: open),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.of(context, AppMotion.short),
              curve: AppMotion.settle,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: BlockBody(
                        block: block,
                        onOpenTimer: block.type.isSingle ? null : widget.onOpenTimer,
                        onOpenExercise: widget.onOpenExercise,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
