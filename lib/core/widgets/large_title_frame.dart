import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/large_title_header_delegate.dart';

/// Крупная шапка экрана, пока прокручивать нечего: загрузка, ошибка, «пусто». Та же
/// геометрия, что у `LargeTitleSliverAppBar`, поэтому, когда данные пришли, заголовок
/// остаётся на месте, а не сменяется другой шапкой.
///
/// Ставится в тело `Scaffold` без `appBar`; строку состояния занимает сама.
class LargeTitleFrame extends StatelessWidget {
  const LargeTitleFrame({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    required this.child,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final header = LargeTitleHeaderDelegate.measured(
          context,
          maxWidth: constraints.maxWidth,
          title: title,
          leading: leading,
          trailing: trailing,
        );

        return Column(
          children: [
            SizedBox(
              height: header.maxExtent,
              child: header.build(context, 0, false),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}
