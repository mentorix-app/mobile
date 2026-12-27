import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_text_action.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Блок выполненного дня (S-11 «выполнено»): свёрнут в строку — чип типа и
/// упражнения через запятую; тап разворачивает в полный блок ([expanded]) и
/// сворачивает обратно. Состояние — [ValueNotifier] здесь же.
class CollapsibleDayBlock extends StatefulWidget {
  const CollapsibleDayBlock({
    super.key,
    required this.block,
    required this.expanded,
  });

  final ProgramBlock block;

  /// Полный вид блока — тот же, что у невыполненного дня.
  final Widget expanded;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final block = widget.block;
    final title = block.leaderboard?.title ?? '';
    final names = [
      for (final e in block.exercises)
        localizedName(name: e.name, nameRu: e.nameRu, localeName: l10n.localeName),
    ].where((n) => n.isNotEmpty).join(', ');
    final summary = [if (title.isNotEmpty) title, if (names.isNotEmpty) names].join(' · ');

    return ValueListenableBuilder<bool>(
      valueListenable: _open,
      builder: (context, open, _) => AnimatedSize(
        duration: AppMotion.of(context, AppMotion.short),
        curve: AppMotion.settle,
        alignment: Alignment.topCenter,
        child: open
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  widget.expanded,
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppTextAction(
                      label: l10n.showLessAction,
                      onPressed: () => _open.value = false,
                    ),
                  ),
                ],
              )
            : Card(
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: () => _open.value = true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          ProgramTag(
                            label: block.hasLeaderboard
                                ? '🏆 ${block.type.label(l10n)}'
                                : block.type.label(l10n),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: tokens.mutedForeground,
                              ),
                            ),
                          ),
                          Icon(Icons.expand_more, color: tokens.mutedForeground),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
