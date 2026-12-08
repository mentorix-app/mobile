import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Карточка-группа строк (`AppMenuItem`) с тонкими разделителями, как
/// сгруппированный список iOS.
class AppMenuGroup extends StatelessWidget {
  const AppMenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(height: 1, thickness: 1, indent: 58, color: tokens.border),
            child,
          ],
        ],
      ),
    );
  }
}
