import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_state.dart';
import 'package:mentorix_app/features/timer/presentation/timer_texts.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_block_card.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_controls.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_dial.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_header.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_result_panel.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_round_counter.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_setup_panel.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Содержимое S-13 «Таймер». Кубит — от маршрута ([TimerCubit] выше в дереве).
///
/// Следит за жизненным циклом приложения: в фоне планирует уведомления о
/// границах интервалов, при возврате снимает их. Выход с идущего таймера —
/// через подтверждение; жест «назад» на iOS при этом отключён (`PopScope`).
class TimerView extends StatefulWidget {
  const TimerView({super.key, required this.block, this.onFinished});

  final ProgramBlock block;

  /// Итог для S-17 / черновика S-14. `null` — кнопки «Записать результат» нет.
  final ValueChanged<TimerResult>? onFinished;

  @override
  State<TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<TimerView> {
  late final TimerCubit _cubit = context.read<TimerCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: _onHide,
      onShow: () => _cubit.enterForeground(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onHide() {
    final l10n = AppLocalizations.of(context);
    final config = _cubit.state.config;
    _cubit.enterBackground(
      (boundary, at) => timerAlertFor(l10n, config, boundary, at),
    );
  }

  Future<void> _close() async {
    final status = _cubit.state.status;
    final active = status == TimerStatus.running || status == TimerStatus.paused;
    if (active) {
      final l10n = AppLocalizations.of(context);
      final stop = await AppConfirmDialog.show(
        context,
        title: l10n.timerExitTitle,
        content: l10n.timerExitBody,
        confirmLabel: l10n.timerExitConfirm,
        cancelLabel: l10n.timerExitCancel,
        destructive: true,
      );
      if (stop != true) return;
    }
    await _cubit.discard();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save(TimerResult result) async {
    await _cubit.discard();
    widget.onFinished?.call(result);
  }

  void _announce(BuildContext context, TimerState state) {
    final l10n = AppLocalizations.of(context);
    final text = timerPhaseAnnouncement(
      l10n,
      state.config.mode,
      state.phase,
      state.round,
    );
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<TimerCubit, TimerState>(
      listenWhen: (previous, current) =>
          previous.phaseIndex != current.phaseIndex ||
          (previous.status != current.status &&
              current.status == TimerStatus.finished),
      listener: (context, state) => switch (state.status) {
        TimerStatus.running || TimerStatus.finished => _announce(context, state),
        _ => null,
      },
      builder: (context, state) {
        final config = state.config;
        final session = state.session;
        final result = state.result;
        final active =
            state.status == TimerStatus.running || state.status == TimerStatus.paused;
        final blockTitle = widget.block.type.label(l10n);
        final modeTitle = config.mode.title(l10n);
        final title = blockTitle == modeTitle ? modeTitle : '$blockTitle · $modeTitle';

        return PopScope(
          canPop: state.status == TimerStatus.setup,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _close();
          },
          child: Scaffold(
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    sliver: SliverList.list(
                      children: [
                        TimerHeader(
                          title: title,
                          subtitle: timerParamsText(l10n, config),
                          muted: state.muted,
                          onClose: _close,
                          onToggleMute: _cubit.toggleMute,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        TimerDial(
                          // Новый таймер (старт, «ещё раз») — новый тикер.
                          key: ValueKey(session?.startedAt),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (active && config.mode.hasTapCounter) ...[
                          TimerRoundCounter(
                            mode: config.mode,
                            value: state.tapRounds,
                            total: config.rounds,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (config.mode != TimerMode.rest) ...[
                          TimerBlockCard(block: widget.block),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        if (state.status == TimerStatus.setup)
                          TimerSetupPanel(state: state)
                        else if (active)
                          TimerControls(
                            status: state.status,
                            showFinish: config.mode != TimerMode.rest,
                          )
                        else if (result != null)
                          TimerResultPanel(
                            mode: config.mode,
                            result: result,
                            onDone: _close,
                            onSave: widget.onFinished == null ||
                                    config.mode == TimerMode.rest
                                ? null
                                : () => _save(result),
                            onAgain: config.mode == TimerMode.rest
                                ? _cubit.restart
                                : null,
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.timerKeepAwakeNote,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.themeExt.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
