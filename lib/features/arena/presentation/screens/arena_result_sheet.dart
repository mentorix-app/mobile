import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/arena_score_validator.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/arena_failure_message.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_error_message.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_action_button.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_result_draft.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_result_form.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_shake.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Ввод результата Арены (S-17, MOB-1.3). Форма под `score_type`, проверка
/// как на сервере, заметка, «Результат увидят атлеты программы и тренер».
/// Открывается только из дня ([showArenaResultSheet]).
class ArenaResultSheet extends StatefulWidget {
  const ArenaResultSheet({super.key, required this.request});

  final ArenaResultRequest request;

  @override
  State<ArenaResultSheet> createState() => _ArenaResultSheetState();
}

class _ArenaResultSheetState extends State<ArenaResultSheet> {
  late final ArenaResultDraft _draft = ArenaResultDraft.from(widget.request);
  final _error = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _draft.dispose();
    _error.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final request = widget.request;
    final score = _draft.score(request.scoreType);
    final note = _draft.note.text;
    final error = score == null
        ? ArenaScoreError.missingValue
        : ArenaScoreValidator.validate(
            request.scoreType,
            score,
            timeCapSec: request.timeCapSec,
            note: note,
          );
    if (error != null) {
      HapticFeedback.heavyImpact();
      _error.value = error.message(l10n, timeCapSec: request.timeCapSec);
      return;
    }
    _error.value = null;
    context.read<LeaderboardResultCubit>().submit(
      leaderboardId: request.leaderboardId,
      scoreType: request.scoreType,
      score: score!,
      note: note,
      programVersionId: request.programVersionId,
    );
  }

  Future<void> _delete(AppLocalizations l10n) async {
    final cubit = context.read<LeaderboardResultCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => GlassDialog(
        title: l10n.arenaDeleteConfirmTitle,
        message: l10n.arenaDeleteConfirmBody,
        actions: [
          GlassDialogAction(
            label: l10n.cancelAction,
            onPressed: () => Navigator.pop(dialog, false),
          ),
          GlassDialogAction(
            label: l10n.arenaDeleteAction,
            isDestructive: true,
            onPressed: () => Navigator.pop(dialog, true),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.delete(widget.request.leaderboardId);
  }

  void _onFailure(ArenaFailure failure, AppLocalizations l10n) {
    if (failure is ArenaProgramChangedFailure) {
      final score = _draft.score(widget.request.scoreType);
      if (score != null) {
        Navigator.of(context).pop(
          ArenaResultProgramChanged(score: score, note: _draft.note.text),
        );
        return;
      }
    }
    _error.value = failure.message(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final request = widget.request;
    final cap = request.timeCapSec;
    final subtitle = [
      request.title,
      ?request.formatLabel,
      if (cap != null) l10n.arenaCapLabel(ArenaScoreFormat.duration(cap)),
    ].join(' · ');

    return BlocConsumer<LeaderboardResultCubit, LeaderboardResultState>(
      listener: (context, state) => switch (state) {
        LeaderboardResultSubmitted(:final outcome) => _close(
          ArenaResultSubmitted(outcome),
        ),
        LeaderboardResultDeleted() => _close(const ArenaResultDeleted()),
        LeaderboardResultFailed(:final failure) => _onFailure(failure, l10n),
        _ => null,
      },
      builder: (context, state) {
        final sending = state is LeaderboardResultSending;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.arenaResultTitle,
                    style: text.headlineSmall?.copyWith(
                      color: ext.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(color: ext.mutedForeground),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ValueListenableBuilder<String?>(
                    valueListenable: _error,
                    builder: (context, error, child) =>
                        ArenaShake(error: error, child: child!),
                    child: ArenaResultForm(request: request, draft: _draft),
                  ),
                  ValueListenableBuilder<String?>(
                    valueListenable: _error,
                    builder: (context, error, _) => error == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(
                              error,
                              style: text.bodySmall?.copyWith(
                                color: ext.destructive,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _draft.note,
                    maxLength: ArenaScoreValidator.maxNoteLength,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: l10n.arenaNoteHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.arenaVisibilityHint,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: ext.mutedForeground),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ArenaActionButton(
                    label: l10n.arenaSubmitAction,
                    accent: true,
                    loading: sending,
                    onPressed: () => _submit(l10n),
                  ),
                  if (request.currentScore != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: sending ? null : () => _delete(l10n),
                      style: TextButton.styleFrom(
                        foregroundColor: ext.destructive,
                      ),
                      child: Text(l10n.arenaDeleteAction),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _close(ArenaResultSheetOutcome outcome) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(outcome);
  }
}
