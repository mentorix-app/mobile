import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Поле ввода на стекле (`GlassContainer` + `TextField`): подпись сверху,
/// ошибка снизу красной строкой. API — как `AppTextField` в Addicted Gym
/// (без встряски при ошибке), цвета — токены Mentorix.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.textInputAction,
    this.onSubmitted,
    this.textCapitalization = TextCapitalization.none,
    this.onTap,
    this.fillColor,
    this.borderColor,
    this.inputFormatters,
    this.autofocus = false,
    this.autofillHints,
    this.focusNode,
  });

  final String? label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextInputType keyboardType;

  /// Текст ошибки под полем; `null` — ошибки нет.
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool readOnly;
  final int minLines;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization textCapitalization;
  final VoidCallback? onTap;
  final Color? fillColor;

  /// Обводка в фокусе; `null` — без обводки.
  final Color? borderColor;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  static const double _radius = AppDimens.fieldRadius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final label = this.label;
    final borderColor = this.borderColor;

    OutlineInputBorder border([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: side,
        );
    final errorSide = BorderSide(
      color: tokens.destructive,
      width: AppDimens.borderEmphasis,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label.isNotEmpty) ...[
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.mutedForeground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        GlassContainer(
          shape: const LiquidRoundedSuperellipse(borderRadius: _radius),
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            enabled: enabled,
            readOnly: readOnly,
            minLines: minLines,
            maxLines: maxLines,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            autofocus: autofocus,
            autofillHints: autofillHints,
            focusNode: focusNode,
            onTap: onTap,
            style: textTheme.bodyLarge?.copyWith(color: tokens.foreground),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: tokens.mutedForeground,
              ),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              filled: fillColor != null,
              fillColor: fillColor,
              error: errorText == null ? null : const SizedBox.shrink(),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: border(),
              enabledBorder: border(),
              disabledBorder: border(),
              focusedBorder: border(
                borderColor == null
                    ? BorderSide.none
                    : BorderSide(
                        color: borderColor,
                        width: AppDimens.borderEmphasis,
                      ),
              ),
              errorBorder: border(errorSide),
              focusedErrorBorder: border(errorSide),
            ),
          ),
        ),
        if (errorText case final error?) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.fieldPaddingH,
            ),
            child: Text(
              error,
              style: textTheme.bodySmall?.copyWith(color: tokens.destructive),
            ),
          ),
        ],
      ],
    );
  }
}
