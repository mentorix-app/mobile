import 'package:flutter/cupertino.dart';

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
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            ?body,
          ],
        ),
      ),
    );
  }
}
