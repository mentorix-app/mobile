import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Вид [AppButton].
enum AppButtonVariant {
  /// Стекло с подписью `foreground` — обычная кнопка.
  glass,

  /// Заливка `primary`, подпись `primary-foreground` — главное действие экрана.
  primary,

  /// Заливка `arena-gradient`, подпись `on-medal` — главная кнопка Арены.
  arena,
}

/// Основная кнопка на стекле во всю ширину (`GlassButton.custom`), высота
/// [defaultHeight] (компактная — [compactHeight]), [expand] `false` — по ширине
/// подписи. [onPressed] `null` — кнопка
/// приглушена; [isLoading] — индикатор вместо иконки, нажатия игнорируются.
/// [foregroundColor] — цвет подписи (по умолчанию из [variant]; для удаления —
/// `destructive`). Из Addicted Gym.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.foregroundColor,
    this.icon,
    this.variant = AppButtonVariant.glass,
    this.height = defaultHeight,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? foregroundColor;
  final Widget? icon;
  final AppButtonVariant variant;
  final double height;

  /// `true` — во всю ширину; `false` — по ширине подписи (кнопка в строке).
  final bool expand;

  static const double defaultHeight = AppDimens.buttonHeight;

  /// Кнопки внутри карточек (блок дня, лист упражнения).
  static const double compactHeight = AppDimens.buttonHeightCompact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final enabled = onPressed != null && !isLoading;
    final color =
        foregroundColor ??
        switch (variant) {
          AppButtonVariant.glass => tokens.foreground,
          AppButtonVariant.primary => tokens.primaryForeground,
          AppButtonVariant.arena => tokens.brand.onMedal,
        };
    final icon = this.icon;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: color,
      ),
    );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox.square(
            dimension: AppDimens.iconMd,
            child: CircularProgressIndicator(strokeWidth: AppDimens.borderThick, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          IconTheme.merge(data: IconThemeData(color: color), child: icon),
          const SizedBox(width: AppSpacing.sm),
        ],
        // По ширине подписи ширина не ограничена: `Flexible` здесь нельзя.
        if (expand) Flexible(child: text) else text,
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null && !isLoading ? AppOpacity.disabled : 1,
        // Без LayoutBuilder: кнопка стоит и в `SliverFillRemaining`, который
        // спрашивает внутреннюю высоту. Ширину задаёт содержимое во всю ширину.
        child: GlassButton.custom(
          onTap: () {
            if (enabled) onPressed!();
          },
          label: label,
          height: height,
          shape: LiquidRoundedSuperellipse(borderRadius: height / 2),
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: switch (variant) {
                AppButtonVariant.glass => tokens.card.withValues(alpha: AppOpacity.strong),
                AppButtonVariant.primary => tokens.primary,
                AppButtonVariant.arena => null,
              },
              gradient: variant == AppButtonVariant.arena
                  ? tokens.brand.arenaGradient
                  : null,
              borderRadius: BorderRadius.circular(height / 2),
              border: variant == AppButtonVariant.glass
                  ? Border.all(color: tokens.border)
                  : null,
            ),
            child: SizedBox(
              width: expand ? double.infinity : null,
              height: height,
              child: expand
                  ? content
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: content,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
