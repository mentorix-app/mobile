import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Строка карточки: подпись, значение и выделение небесным цветом.
typedef ArenaRevealStat = ({String label, String value, bool accent});

/// Карточка раскрытия места (S-18): свой результат, разрыв до следующего места,
/// лидер.
class ArenaRevealStats extends StatelessWidget {
  const ArenaRevealStats({super.key, required this.rows});

  final List<ArenaRevealStat> rows;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    if (rows.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0)
                Divider(
                  height: AppDimens.hairline,
                  thickness: AppDimens.hairline,
                  color: ext.border,
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.label,
                        style: text.bodyMedium?.copyWith(
                          color: ext.mutedForeground,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      row.value,
                      style: text.titleMedium?.copyWith(
                        color: row.accent ? ext.brand.skyText : ext.foreground,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
