import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/sticker_rules.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_cubit.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_state.dart';
import 'package:mentorix_app/features/stickers/presentation/sticker_failure_message.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/big_sticker.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_color_row.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_emoji_row.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_text_counter.dart';
import 'package:mentorix_app/features/workout/presentation/max_code_points_formatter.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Редактор стикера S-22 (MOB-6.5): эмодзи, цвет и текст прямо на стикере.
/// Лист на Liquid Glass поверх оболочки (корневой навигатор). Кубит создаётся
/// здесь, как у маршрута: лист — отдельный экран.
Future<void> showStickerEditor(
  BuildContext context, {
  required DateTime date,
  DaySticker? existing,
}) => GlassSheet.show<void>(
  context: context,
  useRootNavigator: true,
  builder: (context) => BlocProvider(
    create: (_) => GetIt.I<StickerEditorCubit>(param1: date, param2: existing),
    child: StickerEditorSheet(initialText: existing?.text ?? ''),
  ),
);

class StickerEditorSheet extends StatefulWidget {
  const StickerEditorSheet({super.key, required this.initialText});

  final String initialText;

  @override
  State<StickerEditorSheet> createState() => _StickerEditorSheetState();
}

class _StickerEditorSheetState extends State<StickerEditorSheet> {
  late final _controller = TextEditingController(text: widget.initialText);
  late final _length = ValueNotifier<int>(
    StickerRules.length(StickerRules.normalize(widget.initialText)),
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  void _onText() =>
      _length.value = StickerRules.length(StickerRules.normalize(_controller.text));

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _controller.dispose();
    _length.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(StickerEditorCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await GlassDialog.show<bool>(
      context: context,
      title: l10n.stickerEditorRemoveTitle,
      message: l10n.stickerEditorRemoveBody,
      actions: [
        GlassDialogAction(
          label: l10n.stickerEditorCancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        GlassDialogAction(
          label: l10n.stickerEditorRemove,
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed == true) await cubit.delete();
  }

  void _onState(BuildContext context, StickerEditorState state) =>
      switch (state.status) {
        StickerEditorStatus.saved || StickerEditorStatus.deleted => _close(),
        _ => null,
      };

  void _close() {
    HapticFeedback.lightImpact();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<StickerEditorCubit>();

    return BlocConsumer<StickerEditorCubit, StickerEditorState>(
      listener: _onState,
      builder: (context, state) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigSticker(
              icon: state.icon,
              color: state.color,
              child: TextField(
                controller: _controller,
                autofocus: state.existing == null,
                minLines: 3,
                maxLines: 6,
                enabled: !state.isBusy,
                inputFormatters: const [
                  MaxCodePointsFormatter(StickerRules.maxLength),
                ],
                textCapitalization: TextCapitalization.sentences,
                cursorColor: Theme.of(context).colorScheme.primary,
                decoration: InputDecoration(
                  hintText: l10n.stickerEditorHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isCollapsed: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (state.failure != null)
                  Expanded(
                    child: Text(
                      state.failure!.message(l10n),
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.destructive,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                ValueListenableBuilder<int>(
                  valueListenable: _length,
                  builder: (context, length, _) =>
                      StickerTextCounter(length: length),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.stickerEditorIcons, style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            StickerEmojiRow(selected: state.icon, onSelected: cubit.selectIcon),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.stickerEditorColors, style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            StickerColorRow(selected: state.color, onSelected: cubit.selectColor),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                if (state.existing != null) ...[
                  Expanded(
                    child: GlassButton.custom(
                      onTap: () {
                        if (!state.isBusy) _confirmDelete(cubit);
                      },
                      label: l10n.stickerEditorRemove,
                      height: 50,
                      shape: const LiquidRoundedSuperellipse(borderRadius: 25),
                      useOwnLayer: true,
                      quality: GlassQuality.premium,
                      child: Center(
                        child: Text(
                          l10n.stickerEditorRemove,
                          style: textTheme.labelLarge?.copyWith(
                            color: tokens.destructive,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _length,
                    builder: (context, length, _) {
                      final enabled = length > 0 && !state.isBusy;
                      return Opacity(
                        opacity: enabled ? 1 : 0.45,
                        child: GlassButton.custom(
                          onTap: () {
                            if (enabled) cubit.save(_controller.text);
                          },
                          label: l10n.stickerEditorDone,
                          height: 50,
                          shape: const LiquidRoundedSuperellipse(
                            borderRadius: 25,
                          ),
                          useOwnLayer: true,
                          quality: GlassQuality.premium,
                          child: Center(
                            child: Text(
                              l10n.stickerEditorDone,
                              style: textTheme.labelLarge?.copyWith(
                                color: tokens.foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
