import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Строка сгруппированного списка (профиль S-25): цветная плашка с белой
/// иконкой, подпись, справа значение и шеврон или свой [trailing]. Подход —
/// `AppMenuItem` из Addicted Gym; цвета плашек — токены темы Mentorix.
class AppMenuItem extends StatelessWidget {
  const AppMenuItem({
    super.key,
    required this.label,
    this.subtitle,
    this.action,
    this.icon,
    this.accent,
    this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final String label;

  /// Вторая строка под подписью: «Не привязан».
  final String? subtitle;

  /// Кнопка под подписью («Привязать»): не справа, чтобы на узком экране с
  /// крупным шрифтом строка не вылезала за край.
  final Widget? action;
  final IconData? icon;

  /// Цвет плашки под иконкой (белая иконка, контраст ≥ 3:1).
  final Color? accent;

  /// Короткое значение справа: «Вкл.», «Привязан».
  final String? value;
  final Color? valueColor;

  /// Вместо значения и шеврона (кнопка, переключатель).
  final Widget? trailing;
  final VoidCallback? onTap;

  /// «Удалить аккаунт»: красные подпись и иконка на бледной плашке, без шеврона.
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final icon = this.icon;

    // `container` — ненажимаемая строка не сливается с соседней; без `button`
    // читалка произносит строку как обычный текст.
    return Semantics(
      container: true,
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppDimens.menuRowHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: destructive
                          ? tokens.destructive.withValues(
                              alpha: AppOpacity.subtle,
                            )
                          : accent ?? tokens.muted,
                      borderRadius: BorderRadius.circular(AppRadii.component),
                    ),
                    child: SizedBox.square(
                      dimension: AppDimens.menuIconBox,
                      child: Icon(
                        icon,
                        size: AppDimens.iconMd,
                        color: destructive
                            ? tokens.destructive
                            : accent == null
                            ? tokens.foreground
                            : tokens.brand.onBrand,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: textTheme.bodyLarge?.copyWith(
                          color: destructive ? tokens.destructive : null,
                        ),
                      ),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedForeground,
                          ),
                        ),
                      if (action case final action?) ...[
                        const SizedBox(height: AppSpacing.sm),
                        action,
                      ],
                    ],
                  ),
                ),
                if (trailing case final trailing?)
                  trailing
                else ...[
                  if (value case final value?) ...[
                    const SizedBox(width: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimens.menuValueMaxWidth,
                      ),
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: valueColor ?? tokens.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                  if (showChevron && !destructive && onTap != null)
                    Icon(Icons.chevron_right, color: tokens.mutedForeground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
