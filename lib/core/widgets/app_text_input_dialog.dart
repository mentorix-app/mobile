import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_dialog.dart';
import 'package:mentorix_app/core/widgets/app_text_field.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Диалог с одним текстовым полем на стекле. [show] возвращает обрезанный
/// текст или `null` (отмена или пусто). Контроллер создаёт и диспозит сам
/// диалог (`CLAUDE.md`, раздел 1). Из Addicted Gym.
class AppTextInputDialog extends StatefulWidget {
  const AppTextInputDialog({
    super.key,
    required this.title,
    this.message,
    this.initial = '',
    this.prefixText,
    this.hintText,
    this.maxLength,
    this.inputFormatters = const [],
    this.keyboardType = TextInputType.text,
    this.confirmLabel,
  });

  final String title;
  final String? message;
  final String initial;
  final String? prefixText;
  final String? hintText;
  final int? maxLength;
  final List<TextInputFormatter> inputFormatters;
  final TextInputType keyboardType;

  /// По умолчанию «Сохранить».
  final String? confirmLabel;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? message,
    String initial = '',
    String? prefixText,
    String? hintText,
    int? maxLength,
    List<TextInputFormatter> inputFormatters = const [],
    TextInputType keyboardType = TextInputType.text,
    String? confirmLabel,
  }) async {
    final value = await showAppDialog<String>(
      context,
      barrierDismissible: false,
      builder: (_) => AppTextInputDialog(
        title: title,
        message: message,
        initial: initial,
        prefixText: prefixText,
        hintText: hintText,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        confirmLabel: confirmLabel,
      ),
    );
    FocusManager.instance.primaryFocus?.unfocus();
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  State<AppTextInputDialog> createState() => _AppTextInputDialogState();
}

class _AppTextInputDialogState extends State<AppTextInputDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  )..selection = TextSelection.collapsed(offset: widget.initial.length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final l10n = AppLocalizations.of(context);
    final prefix = widget.prefixText;

    return GlassDialog(
      title: widget.title,
      message: widget.message,
      content: AppTextField(
        hint: widget.hintText ?? '',
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          ...widget.inputFormatters,
          if (widget.maxLength case final max?)
            LengthLimitingTextInputFormatter(max),
        ],
        onSubmitted: (_) => _submit(),
        prefixIcon: prefix == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.lg,
                  end: AppSpacing.xs,
                ),
                child: Text(
                  prefix,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: tokens.mutedForeground,
                  ),
                ),
              ),
      ),
      actions: [
        GlassDialogAction(
          label: l10n.cancelAction,
          onPressed: () => Navigator.pop(context),
        ),
        GlassDialogAction(
          label: widget.confirmLabel ?? l10n.saveAction,
          isPrimary: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
