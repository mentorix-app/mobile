import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Нижняя панель клиента на Liquid Glass (`liquid_glass_widgets`): до пяти
/// вкладок (S-07) с иконкой и подписью, плавает над контентом.
///
/// Подписи ужимаются, чтобы самая длинная влезла в слот (подход Addicted Gym):
/// у пяти вкладок слот узкий, а «Тренировки» и «Workouts» длинные. Цвета —
/// токены темы: выбранная вкладка `primary` (инверсия в тёмной теме),
/// остальные `muted-foreground`. При «Повышенном контрасте» пакет сам заменяет
/// шейдер на матовую поверхность.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.badges = const {},
  });

  final List<ShellTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Вкладки с точкой «есть новое».
  final Set<ShellTab> badges;

  /// Панель и поля вокруг неё: пакет добавляет `verticalPadding` сверху и снизу.
  static const double barHeight = 62;
  static const double verticalPadding = 6;
  static const double horizontalPadding = 12;
  static const double maxLabelFontSize = 11;
  static const double _tabSidePadding = 6;

  /// Кегль подписей: [maxLabelFontSize], если самая длинная влезает в слот,
  /// иначе меньше ровно настолько, чтобы влезла (с учётом масштаба шрифта).
  static double labelFontSize(
    BuildContext context,
    List<String> labels,
    double barWidth,
  ) {
    if (labels.isEmpty) return maxLabelFontSize;
    final slot =
        (barWidth - 2 * horizontalPadding) / labels.length - _tabSidePadding;
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontSize: maxLabelFontSize,
      fontWeight: FontWeight.w600,
    );
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    if (widest <= slot || widest == 0) return maxLabelFontSize;
    return maxLabelFontSize * slot / widest * 0.98;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final labels = [for (final tab in tabs) tab.label(l10n)];

    // Вне `GlassScaffold` панель сама не обходит индикатор «домой»: без
    // `SafeArea` нижний край обрезается.
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => GlassTabBar.bottom(
          selectedIndex: currentIndex,
          onTabSelected: (index) {
            if (index != currentIndex) HapticFeedback.selectionClick();
            onTap(index);
          },
          barHeight: barHeight,
          verticalPadding: verticalPadding,
          // Настоящая рефракция на Impeller (iOS, Android); обычный уровень
          // только размывает, и контент под панелью не просвечивает.
          quality: GlassQuality.premium,
          horizontalPadding: horizontalPadding,
          labelFontSize: labelFontSize(context, labels, constraints.maxWidth),
          selectedLabelColor: tokens.primary,
          unselectedLabelColor: tokens.mutedForeground,
          selectedIconColor: tokens.primary,
          unselectedIconColor: tokens.mutedForeground,
          tabs: [
            for (final (index, tab) in tabs.indexed)
              GlassTab(
                icon: Badge(
                  isLabelVisible: badges.contains(tab),
                  backgroundColor: tokens.destructive,
                  child: Icon(tab.icon),
                ),
                label: labels[index],
                semanticLabel: badges.contains(tab)
                    ? l10n.navTabHasNews(labels[index])
                    : labels[index],
              ),
          ],
        ),
      ),
    );
  }
}
