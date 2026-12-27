import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_expand_chevron.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка раскрытия под свёрнутым содержимым: слева [label] («Показать
/// полностью», «Ещё 5 недель»), справа шеврон. Раскрыто — остаётся один шеврон
/// вверх на том же месте, слова «Свернуть» нет: оно только для читалок.
class AppExpandToggle extends StatelessWidget {
  const AppExpandToggle({
    super.key,
    required this.label,
    required this.expanded,
    required this.onPressed,
  });

  final String label;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: expanded,
    label: expanded ? AppLocalizations.of(context).showLessAction : label,
    excludeSemantics: true,
    onTap: onPressed,
    child: InkWell(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimens.buttonHeightCompact,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                expanded ? '' : label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: context.themeExt.foreground,
                ),
              ),
            ),
            AppExpandChevron(expanded: expanded),
          ],
        ),
      ),
    ),
  );
}
