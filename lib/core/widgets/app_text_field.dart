import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Матовый прямоугольный инпут: подпись сверху,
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

  /// Цвет обводки в фокусе; `null` — primary темы.
  final Color? borderColor;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  static const double _radius = AppRadii.component;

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
        TextField(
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
          style: textTheme.bodyLarge?.copyWith(
            color: enabled
                ? tokens.foreground
                : tokens.foreground.withValues(alpha: AppOpacity.disabled),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: textTheme.bodyLarge?.copyWith(
              color: tokens.mutedForeground,
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: fillColor ?? (readOnly ? tokens.card : tokens.muted),
            error: errorText == null ? null : const SizedBox.shrink(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            border: border(BorderSide(color: tokens.input)),
            enabledBorder: border(BorderSide(color: tokens.input)),
            disabledBorder: border(BorderSide(color: tokens.border)),
            focusedBorder: border(
              BorderSide(
                color: readOnly ? tokens.border : borderColor ?? tokens.primary,
                width: AppDimens.borderEmphasis,
              ),
            ),
            errorBorder: border(errorSide),
            focusedErrorBorder: border(errorSide),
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
