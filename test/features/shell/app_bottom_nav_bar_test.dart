import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/features/shell/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:mentorix_app/features/shell/presentation/widgets/shell_branch_container.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pumpBar(
    WidgetTester tester, {
    required double width,
    required Locale locale,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            tabs: ShellTab.values,
            currentIndex: 1,
            onTap: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('подписи вкладок видны целиком', () {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final width in [320.0, 360.0, 375.0, 402.0]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          testWidgets('$locale, $width px, шрифт ×$scale', (tester) async {
            await pumpBar(
              tester,
              width: width,
              locale: locale,
              textScale: scale,
            );

            final l10n = lookupAppLocalizations(locale);
            final cell = AppBottomNavBar.cellWidth(
              width,
              ShellTab.values.length,
            );
            for (final tab in ShellTab.values) {
              final paragraphs = tester.renderObjectList<RenderParagraph>(
                find.descendant(
                  of: find.text(tab.label(l10n)),
                  matching: find.byType(RichText),
                ),
              );
              expect(paragraphs, isNotEmpty);
              for (final paragraph in paragraphs) {
                final needed = paragraph.getMaxIntrinsicWidth(double.infinity);
                expect(
                  needed,
                  lessThanOrEqualTo(paragraph.size.width + 0.01),
                  reason: '«${tab.label(l10n)}» обрезана многоточием',
                );
                expect(
                  needed,
                  lessThanOrEqualTo(cell - 2 * AppBottomNavBar.minPadding + 0.01),
                  reason: '«${tab.label(l10n)}» касается края пилюли',
                );
              }
            }
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  group('смена вкладки', () {
    Widget container(int index, {bool reduced = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ShellBranchContainer(
          currentIndex: index,
          children: const [Text('one'), Text('two')],
        ),
      ),
    );
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity
        .value;
    double dx(WidgetTester tester) => tester
        .widget<SlideTransition>(find.byType(SlideTransition))
        .position
        .value
        .dx;

    testWidgets('новая вкладка проявляется со стороны нажатия', (tester) async {
      await tester.pumpWidget(container(0));
      expect(opacity(tester), 1);

      await tester.pumpWidget(container(1));
      expect(opacity(tester), 0);
      expect(dx(tester), greaterThan(0));
      await tester.pumpAndSettle();
      expect(opacity(tester), 1);
      expect(dx(tester), 0);
      expect(find.text('two'), findsOneWidget);
      expect(find.text('one'), findsNothing);

      await tester.pumpWidget(container(0));
      expect(dx(tester), lessThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('«Уменьшение движения»: сразу на месте', (tester) async {
      await tester.pumpWidget(container(0, reduced: true));
      await tester.pumpWidget(container(1, reduced: true));
      expect(opacity(tester), 1);
      expect(dx(tester), 0);
    });
  });
}
