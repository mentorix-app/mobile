import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Крестик в углу листа (`AppSheetFrame`): закрыть можно и им, а не только
/// свайпом вниз. Кружок небольшой, зона нажатия — 44.
class AppSheetCloseButton extends StatelessWidget {
  const AppSheetCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context).closeAction,
      excludeSemantics: true,
      onTap: () => Navigator.of(context).maybePop(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // `maybePop` спрашивает `PopScope`: во время отправки лист не закрыть.
        onTap: () => Navigator.of(context).maybePop(),
        child: SizedBox.square(
          dimension: AppDimens.buttonHeightCompact,
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.muted,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: AppDimens.sheetCloseButton,
                child: Icon(
                  Icons.close,
                  size: AppDimens.iconMd,
                  color: tokens.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
