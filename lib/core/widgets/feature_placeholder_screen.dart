import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Заглушка экрана, который делается в другой ветке (Сегодня, Арена,
/// Уведомления, Health). Оркестратор заменяет её настоящим экраном в одном
/// месте — в билдере маршрута (`shell_tabs.dart`, `app_router.dart`).
class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    this.icon = Icons.construction_rounded,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: context.canPop() ? const AppBackButton() : null,
      ),
      body: EmptyState(
        icon: icon,
        title: title,
        body: l10n.shellComingSoon,
      ),
    );
  }
}
