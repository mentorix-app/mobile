import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Одно поле (минуты или секунды) в `ArenaTimeFields`: только цифры, больше [max]
/// ввести нельзя; при входе в поле старое значение выделено.
class ArenaTimeField extends StatelessWidget {
  const ArenaTimeField({
    super.key,
    required this.controller,
    required this.label,
    required this.max,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final int max;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            TextInputFormatter.withFunction(
              (old, value) =>
                  (int.tryParse(value.text) ?? 0) > max ||
                      value.text.length > '$max'.length
                  ? old
                  : value,
            ),
          ],
          style: textTheme.headlineMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            hintText: '00',
            semanticCounterText: label,
          ),
          onTap: () => controller.selection = TextSelection(
            baseOffset: 0,
            extentOffset: controller.text.length,
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: tokens.mutedForeground),
        ),
      ],
    );
  }
}
