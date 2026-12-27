import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_switch_tile.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_state.dart';
import 'package:mentorix_app/features/reminders/presentation/notification_category_label.dart';
import 'package:mentorix_app/features/reminders/presentation/notification_settings_failure_message.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Переключатели категорий: загрузка — скелетон, не загрузились — ошибка с
/// «Повторить» (без значений с сервера переключать нечего).
class NotificationCategoriesCard extends StatelessWidget {
  const NotificationCategoriesCard({
    super.key,
    required this.state,
    required this.onChanged,
    required this.onRetry,
  });

  final NotificationSettingsState state;
  final void Function(NotificationCategory category, bool enabled) onChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = state.categories;
    final failure = state.failure;

    if (categories == null && failure == null) {
      return SkeletonBox(
        height: AppDimens.rowHeight * NotificationCategory.values.length,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: categories == null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(failure!.message(l10n)),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.retryAction,
                    onPressed: onRetry,
                    height: AppButton.compactHeight,
                    expand: false,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                for (final MapEntry(key: category, value: enabled)
                    in categories.entries)
                  AppSwitchTile(
                    key: ValueKey(category.key),
                    title: category.label(l10n),
                    value: enabled,
                    onChanged: (value) => onChanged(category, value),
                  ),
              ],
            ),
    );
  }
}
