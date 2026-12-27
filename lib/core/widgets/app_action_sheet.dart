import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/core/widgets/app_sheet.dart';

/// Пункт [AppActionSheet].
typedef AppSheetAction<T> = ({
  String label,
  T value,
  IconData? icon,
  bool destructive,
});

/// Лист с выбором действия: одинаковый матовый вид на iOS и Android. Результат —
/// `value` пункта или `null`, если лист закрыли.
class AppActionSheet<T> extends StatelessWidget {
  const AppActionSheet({super.key, required this.title, required this.actions});

  final String title;
  final List<AppSheetAction<T>> actions;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<AppSheetAction<T>> actions,
  }) => AppSheet.show<T>(
    context,
    builder: (_) => AppActionSheet<T>(title: title, actions: actions),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.themeExt.mutedForeground,
                ),
              ),
            ),
          ),
          for (final action in actions)
            AppMenuItem(
              label: action.label,
              icon: action.icon,
              destructive: action.destructive,
              showChevron: false,
              onTap: () => Navigator.of(context).pop(action.value),
            ),
        ],
      ),
    ),
  );
}
