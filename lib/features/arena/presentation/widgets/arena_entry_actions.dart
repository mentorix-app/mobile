import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Пункт листа действий.
typedef ArenaSheetAction<T> = ({String label, T value, bool destructive});

/// Лист действий над строкой рейтинга: системный action sheet на iOS, нижний
/// лист на Android. Подход перенесён из `FriendActionSheet` Addicted Gym.
abstract final class ArenaEntryActions {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<ArenaSheetAction<T>> actions,
  }) {
    final l10n = AppLocalizations.of(context);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return showCupertinoModalPopup<T>(
        context: context,
        useRootNavigator: true,
        builder: (sheet) => CupertinoActionSheet(
          title: Text(title),
          actions: [
            for (final a in actions)
              CupertinoActionSheetAction(
                isDestructiveAction: a.destructive,
                onPressed: () => Navigator.of(sheet).pop(a.value),
                child: Text(a.label),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(sheet).pop(),
            child: Text(l10n.cancelAction),
          ),
        ),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(title, style: Theme.of(sheet).textTheme.titleSmall),
            ),
            for (final a in actions)
              ListTile(
                title: Text(
                  a.label,
                  style: a.destructive
                      ? TextStyle(color: Theme.of(sheet).colorScheme.error)
                      : null,
                ),
                onTap: () => Navigator.of(sheet).pop(a.value),
              ),
          ],
        ),
      ),
    );
  }
}
