import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_loader.dart';

/// Вид [AppButton].
enum AppButtonVariant {
  /// Нейтральная матовая кнопка с обводкой — второстепенное действие.
  neutral,

  /// Заливка primary — главное действие экрана.
  primary,

  /// Фирменная заливка arena-gradient.
  arena,

  /// Без фона и границы — отказ или шаг в сторону («Позже», «Пропустить»).
  text,
}

/// Матовая кнопка действия по образцу AppFlatButton Addicted Gym.
/// Цвета и размеры — только из темы Mentorix;
/// Высота — минимальная: при крупном шрифте подпись может занять две строки.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.foregroundColor,
    this.backgroundColor,
    this.icon,
    this.variant = AppButtonVariant.neutral,
    this.height = defaultHeight,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Widget? icon;
  final AppButtonVariant variant;
  final double height;

  /// true — во всю ширину; false — по ширине подписи.
  final bool expand;

  static const double defaultHeight = AppDimens.buttonHeight;
  static const double compactHeight = AppDimens.buttonHeightCompact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final enabled = onPressed != null && !isLoading;
    final color =
        foregroundColor ??
        switch (variant) {
          AppButtonVariant.neutral => tokens.cardForeground,
          AppButtonVariant.primary => tokens.primaryForeground,
          AppButtonVariant.arena => tokens.brand.onMedal,
          AppButtonVariant.text => tokens.mutedForeground,
        };
    final fill =
        backgroundColor ??
        switch (variant) {
          AppButtonVariant.neutral => tokens.card,
          AppButtonVariant.primary => tokens.primary,
          AppButtonVariant.arena || AppButtonVariant.text => null,
        };
    final radius = BorderRadius.circular(AppRadii.component);
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          AppLoader(size: AppDimens.iconMd, color: color),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon case final icon?) ...[
          IconTheme.merge(
            data: IconThemeData(color: color),
            child: icon,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          // Одно слово («Таймер») в узкой кнопке не рвётся по буквам.
          child: label.contains(' ')
              ? text
              : FittedBox(fit: BoxFit.scaleDown, child: text),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null && !isLoading ? AppOpacity.disabled : 1,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              color: fill,
              gradient: variant == AppButtonVariant.arena
                  ? tokens.brand.arenaGradient
                  : null,
              borderRadius: radius,
              border: variant == AppButtonVariant.neutral
                  ? Border.all(
                      color: foregroundColor == tokens.destructive
                          ? tokens.destructive
                          : tokens.border,
                    )
                  : null,
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: enabled ? onPressed : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: SizedBox(
                  width: expand ? double.infinity : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: expand ? AppSpacing.md : AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
