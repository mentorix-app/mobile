import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Текст диалога на стекле и необязательный виджет под ним в прокручиваемой
/// области не выше половины экрана. Стиль текста — как у `GlassDialog.message`.
class AppDialogScrollBody extends StatelessWidget {
  const AppDialogScrollBody({super.key, required this.message, this.body});

  final String message;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final body = this.body;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: AppDimens.lineHeightRelaxed,
                color: context.themeExt.mutedForeground,
              ),
            ),
            ?body,
          ],
        ),
      ),
    );
  }
}
