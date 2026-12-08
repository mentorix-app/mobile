import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_glass_icon_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «− 142 +»: круглые стеклянные кнопки и число между ними, которое можно
/// набрать с клавиатуры. Подход — `GramsStepper` Addicted Gym. [step] — шаг
/// кнопок (0,25 для кг), [decimal] — дробная клавиатура.
class ArenaNumberStepper extends StatelessWidget {
  const ArenaNumberStepper({
    super.key,
    required this.controller,
    required this.label,
    this.step = 1,
    this.min = 0,
    this.max = 100000,
    this.decimal = false,
    this.unit,
  });

  final TextEditingController controller;
  final String label;
  final num step;
  final num min;
  final num max;
  final bool decimal;
  final String? unit;

  /// Значение поля: запятая и точка — обе разделители дроби.
  static num? parse(String text) {
    final cleaned = text.trim().replaceAll(',', '.').replaceAll(' ', '');
    return cleaned.isEmpty ? null : num.tryParse(cleaned);
  }

  void _step(int direction, String localeName) {
    HapticFeedback.selectionClick();
    final current = parse(controller.text) ?? 0;
    final next = (current + step * direction).clamp(min, max);
    final text = decimal
        ? (next == next.roundToDouble()
              ? next.toInt().toString()
              : next.toStringAsFixed(2).replaceAll(RegExp(r'0$'), ''))
        : next.toInt().toString();
    controller.text = localeName == 'ru' ? text.replaceAll('.', ',') : text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    Widget button(IconData icon, String tooltip, int direction) =>
        AppGlassIconButton(
          icon: icon,
          color: ext.foreground,
          
          semanticLabel: tooltip,
          onPressed: () => _step(direction, l10n.localeName),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall?.copyWith(color: ext.mutedForeground)),
        const SizedBox(height: AppSpacing.sm),
        GlassBackdropGroup(
          child: Row(
            children: [
              button(Icons.remove, l10n.arenaDecrease, -1),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.numberWithOptions(decimal: decimal),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
                    ),
                  ],
                  style: text.headlineSmall?.copyWith(
                    color: ext.foreground,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    suffixText: unit,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              button(Icons.add, l10n.arenaIncrease, 1),
            ],
          ),
        ),
      ],
    );
  }
}
