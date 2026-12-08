import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_dialog.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Диалог ввода числа на стекле: крупная цифра, [suffix] («кг», «мин»),
/// значение ограничено [min]…[max]. Запятая принимается как точка. [show]
/// возвращает число или `null` (отмена или не число). Из Addicted Gym.
class AppNumberInputDialog extends StatefulWidget {
  const AppNumberInputDialog({
    super.key,
    required this.title,
    required this.initial,
    this.suffix,
    this.decimal = false,
    this.min = 0,
    this.max = 999,
  });

  final String title;
  final double initial;
  final String? suffix;
  final bool decimal;
  final double min;
  final double max;

  static Future<double?> show(
    BuildContext context, {
    required String title,
    required double initial,
    String? suffix,
    bool decimal = false,
    double min = 0,
    double max = 999,
  }) async {
    final value = await showAppDialog<double>(
      context,
      barrierDismissible: false,
      builder: (_) => AppNumberInputDialog(
        title: title,
        initial: initial,
        suffix: suffix,
        decimal: decimal,
        min: min,
        max: max,
      ),
    );
    FocusManager.instance.primaryFocus?.unfocus();
    return value;
  }

  @override
  State<AppNumberInputDialog> createState() => _AppNumberInputDialogState();
}

class _AppNumberInputDialogState extends State<AppNumberInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final text = widget.decimal
        ? widget.initial.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')
        : widget.initial.toStringAsFixed(0);
    _controller = TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_controller.text.replaceAll(',', '.'));
    Navigator.pop(context, value?.clamp(widget.min, widget.max).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return GlassDialog(
      title: widget.title,
      content: TextField(
        controller: _controller,
        autofocus: true,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: widget.decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            widget.decimal ? RegExp(r'[\d.,]') : RegExp(r'\d'),
          ),
          if (widget.decimal)
            TextInputFormatter.withFunction(
              (_, value) =>
                  value.copyWith(text: value.text.replaceAll(',', '.')),
            ),
        ],
        onSubmitted: (_) => _submit(),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        style: textTheme.headlineMedium?.copyWith(
          color: tokens.foreground,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        decoration: InputDecoration(
          suffixText: widget.suffix,
          suffixStyle: textTheme.bodyLarge?.copyWith(
            color: tokens.mutedForeground,
          ),
          filled: true,
          fillColor: tokens.muted,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        GlassDialogAction(
          label: l10n.cancelAction,
          onPressed: () => Navigator.pop(context),
        ),
        GlassDialogAction(
          label: l10n.doneAction,
          isPrimary: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
