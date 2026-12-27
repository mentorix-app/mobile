import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Полоса прогресса программы — одна на все карточки: «Тренировки», программа,
/// статистика. [value] — доля от 0 до 1.
///
/// Экранным читалкам полоса говорит словами ([semanticsValue], «3 из 12»). Само
/// значение индикатору не отдаём: `LinearProgressIndicator` ждёт там число и на
/// тексте падает.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.semanticsLabel,
    this.semanticsValue,
  });

  final double value;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Semantics(
      label: semanticsLabel,
      value: semanticsValue,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: LinearProgressIndicator(
            value: value.clamp(0, 1).toDouble(),
            minHeight: AppDimens.progressBar,
            backgroundColor: tokens.muted,
            color: tokens.brand.sky,
          ),
        ),
      ),
    );
  }
}
