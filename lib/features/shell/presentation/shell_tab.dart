import 'package:flutter/material.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Вкладки оболочки клиента (S-07) в порядке панели. Один список на роутер
/// (ветки `StatefulShellRoute`) и панель: индексы веток и кнопок совпадают.
enum ShellTab {
  today(RouteNames.home, Icons.home_outlined, Icons.home_rounded),
  trainers(
    RouteNames.trainers,
    Icons.fitness_center_rounded,
    Icons.fitness_center_rounded,
  ),
  arena(
    RouteNames.arena,
    Icons.emoji_events_outlined,
    Icons.emoji_events_rounded,
  ),
  progress(RouteNames.progress, Icons.insights_rounded, Icons.insights_rounded),
  profile(
    RouteNames.profile,
    Icons.person_outline_rounded,
    Icons.person_rounded,
  );

  const ShellTab(this.rootPath, this.icon, this.selectedIcon);

  /// Корень стека вкладки.
  final String rootPath;
  final IconData icon;

  /// Выбранная вкладка — залитая иконка: цвет в ахромной палитре различается
  /// слабо.
  final IconData selectedIcon;

  String label(AppLocalizations l10n) => switch (this) {
    ShellTab.today => l10n.navToday,
    ShellTab.trainers => l10n.navWorkouts,
    ShellTab.arena => l10n.navArena,
    ShellTab.progress => l10n.navProgress,
    ShellTab.profile => l10n.navProfile,
  };

  /// Вкладки, включённые флагами (C-11): выключенная фича скрыта целиком.
  static List<ShellTab> enabled(FeatureFlags flags) => [
    for (final tab in values)
      if (switch (tab) {
        ShellTab.today => flags.today,
        ShellTab.arena => flags.arena,
        _ => true,
      })
        tab,
  ];
}
