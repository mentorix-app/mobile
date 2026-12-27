import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Выполнено»: галочка цветом успеха и подпись рядом, чтобы смысл не держался
/// на цвете. Тот же цвет, что у карточки выполненного дня.
class CompletedStatus extends StatelessWidget {
  const CompletedStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, size: AppDimens.iconMd, color: context.themeExt.brand.successText),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            AppLocalizations.of(context).dayCompleted,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
