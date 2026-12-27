import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Нижняя панель клиента на Liquid Glass (`liquid_glass_widgets`): до пяти
/// вкладок (S-07) с иконкой и подписью, плавает над контентом.
///
/// Индикатор — пилюля под выбранной вкладкой: она переезжает и растягивается к
/// новой вкладке, её можно вести пальцем (подход Addicted Gym). Подписи всегда
/// видны целиком: пакет обрезает длинную многоточием, поэтому кегль считается по
/// самой длинной ([labelFontSize]). Цвета — токены темы: выбранная вкладка
/// `primary` (инверсия в тёмной теме) и залитая иконка, остальные
/// `muted-foreground`. При «Повышенном контрасте» пакет сам заменяет шейдер на
/// матовую поверхность.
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

  /// Мельче подпись не ужимается, пока есть за счёт чего: сначала уходят поля
  /// внутри пилюли ([comfortPadding] → [minPadding]).
  static const double minReadableFontSize = 9.5;

  /// Пакет отступает от края дорожки (ряд вкладок и пилюля) по 4 с каждой
  /// стороны и только потом делит её на равные ячейки.
  static const double _trackInset = 4;

  /// Воздух вокруг самой длинной подписи внутри пилюли: желаемый и наименьший.
  static const double comfortPadding = 5;
  static const double minPadding = 3;

  /// Запас при ужатии: чуть меньше точного, чтобы подгонка сошлась.
  static const double _shrinkMargin = 0.99;

  /// Ширина ячейки вкладки — и пилюли — на панели шириной [barWidth].
  static double cellWidth(double barWidth, int tabCount) =>
      (barWidth - 2 * horizontalPadding - 2 * _trackInset) / tabCount;

  /// Один кегль на все вкладки: наибольший, до [maxLabelFontSize], при котором
  /// самая длинная из [labels] помещается в свою ячейку. Ширина измеряется, а не
  /// прикидывается, поэтому учитывает язык, шрифт и системный масштаб.
  static double labelFontSize(
    BuildContext context,
    List<String> labels,
    double barWidth,
  ) {
    if (labels.isEmpty) return maxLabelFontSize;
    final cell = cellWidth(barWidth, labels.length);
    // У выбранной вкладки начертание шире.
    final style = DefaultTextStyle.of(
      context,
    ).style.copyWith(fontWeight: FontWeight.w600);
    final scaler = MediaQuery.textScalerOf(context);

    double widestAt(double fontSize) {
      var widest = 0.0;
      for (final label in labels) {
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: style.copyWith(fontSize: fontSize),
          ),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
      return widest;
    }

    // Ширина растёт не строго вместе с кеглем (межбуквенный интервал постоянный,
    // метрики округляются), поэтому после пересчёта подпись меряется снова.
    double fit(double padding) {
      final room = cell - 2 * padding;
      var size = maxLabelFontSize;
      for (var widest = widestAt(size); widest > room; widest = widestAt(size)) {
        size *= room / widest * _shrinkMargin;
      }
      return size;
    }

    final comfortable = fit(comfortPadding);
    if (comfortable >= minReadableFontSize) return comfortable;
    return math.min(fit(minPadding), minReadableFontSize);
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
          indicatorColor: tokens.primary.withValues(alpha: AppOpacity.subtle),
          tabs: [
            for (final (index, tab) in tabs.indexed)
              GlassTab(
                icon: Badge(
                  isLabelVisible: badges.contains(tab),
                  backgroundColor: tokens.destructive,
                  child: Icon(tab.icon),
                ),
                activeIcon: Badge(
                  isLabelVisible: badges.contains(tab),
                  backgroundColor: tokens.destructive,
                  child: Icon(tab.selectedIcon),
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
