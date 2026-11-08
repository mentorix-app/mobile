import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Нижняя панель клиента на Liquid Glass (`liquid_glass_widgets`): три вкладки,
/// плавает над контентом, прокручиваемым под ней.
///
/// Только иконки; название вкладки читают VoiceOver и TalkBack (`semanticLabel`).
/// Цвета — токены темы: выбранная вкладка `primary` (инверсия в тёмной теме),
/// остальные `muted-foreground`. При включённом «Повышенном контрасте» пакет сам
/// заменяет шейдер на матовую поверхность.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Панель и поля вокруг неё: пакет добавляет `verticalPadding` сверху и снизу.
  static const double barHeight = 62;
  static const double verticalPadding = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    // Вне `GlassScaffold` панель сама не обходит индикатор «домой»: без
    // `SafeArea` нижний край обрезается.
    return SafeArea(
      top: false,
      child: GlassTabBar.bottom(
        selectedIndex: currentIndex,
        onTabSelected: onTap,
        barHeight: barHeight,
        verticalPadding: verticalPadding,
        // Настоящая рефракция на Impeller (iOS, Android); обычный уровень только
        // размывает, и прокручиваемый под панелью контент не просвечивает.
        quality: GlassQuality.premium,
        horizontalPadding: 16,
        selectedIconColor: tokens.primary,
        unselectedIconColor: tokens.mutedForeground,
        tabs: [
          GlassTab(
            icon: const Icon(Icons.fitness_center_rounded),
            semanticLabel: l10n.navWorkouts,
          ),
          GlassTab(
            icon: const Icon(Icons.insights_rounded),
            semanticLabel: l10n.navProgress,
          ),
          GlassTab(
            icon: const Icon(Icons.person_rounded),
            semanticLabel: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
