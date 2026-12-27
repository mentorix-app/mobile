import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:mentorix_app/core/widgets/app_sheet_close_button.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_action_sheet.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/core/widgets/app_segments_row.dart';
import 'package:mentorix_app/core/widgets/app_segments_scroll_row.dart';
import 'package:mentorix_app/core/widgets/app_sheet.dart';
import 'package:mentorix_app/core/widgets/app_sheet_frame.dart';
import 'package:mentorix_app/core/widgets/app_sheet_header.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    ThemeData? theme,
    double textScale = 1,
    EdgeInsets viewInsets = EdgeInsets.zero,
  }) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            viewInsets: viewInsets,
          ),
          child: child!,
        ),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Widget opener(void Function(BuildContext context) open) => Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  );

  group('AppSheet', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      testWidgets('матовая поверхность из темы, ${theme.brightness.name}', (
        tester,
      ) async {
        await pump(
          tester,
          theme: theme,
          opener(
            (context) => AppSheet.show<void>(
              context,
              builder: (_) => const AppSheetFrame(
                header: AppSheetHeader(title: 'Заголовок', subtitle: 'Строка'),
                child: Text('Содержимое'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final surface = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(surface.color, theme.extension<AppThemeExtension>()!.popover);
        expect(surface.color!.a, 1, reason: 'лист непрозрачный');
        expect(find.byType(BackdropFilter), findsNothing);
      });
    }

    testWidgets('высота по содержимому, но не больше 90 %; крестик закрывает', (
      tester,
    ) async {
      var rows = 2;
      await pump(
        tester,
        opener(
          (context) => AppSheet.show<void>(
            context,
            builder: (_) => AppSheetFrame(
              child: Column(
                children: [
                  for (var i = 0; i < rows; i++)
                    SizedBox(height: 40, child: Text('строка $i')),
                ],
              ),
            ),
          ),
        ),
      );
      double height() => tester.getSize(find.byType(BottomSheet)).height;

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(height(), lessThan(568 / 2));
      await tester.tap(find.byType(AppSheetCloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);

      rows = 40;
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(height(), closeTo(568 * 0.9, 0.5));
      expect(find.byType(AppSheetCloseButton).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('длинный лист с клавиатурой: заголовок на месте, низ виден', (
      tester,
    ) async {
      await pump(
        tester,
        viewInsets: const EdgeInsets.only(bottom: 260),
        opener(
          (context) => AppSheet.show<void>(
            context,
            builder: (_) => AppSheetFrame(
              header: const AppSheetHeader(title: 'Заголовок'),
              child: Column(
                children: [
                  for (var i = 0; i < 20; i++)
                    SizedBox(height: 40, child: Text('строка $i')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('строка 19'),
        200,
        scrollable: find.descendant(
          of: find.byType(AppSheetFrame),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Заголовок').hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.text('строка 19')).bottom,
        lessThanOrEqualTo(568 - 260),
      );
    });

    testWidgets('лист действий возвращает выбранное значение', (tester) async {
      String? picked;
      await pump(
        tester,
        textScale: 2,
        opener(
          (context) async => picked = await AppActionSheet.show<String>(
            context,
            title: 'Пётр',
            actions: const [
              (label: 'Реакция', value: 'react', icon: null, destructive: false),
              (label: 'Жалоба', value: 'report', icon: null, destructive: true),
            ],
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Жалоба'));
      await tester.pumpAndSettle();

      expect(picked, 'report');
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('AppSegmentedControl', () {
    testWidgets('короткие подписи делят ширину поровну', (tester) async {
      String? picked;
      await pump(
        tester,
        AppSegmentedControl<String>(
          options: const [('Неделя', 'w'), ('Месяц', 'm')],
          selected: 'w',
          onSelected: (value) => picked = value,
        ),
      );
      expect(find.byType(AppSegmentsRow), findsOneWidget);

      await tester.tap(find.text('Неделя'));
      expect(picked, isNull, reason: 'уже выбран');
      await tester.tap(find.text('Месяц'));
      expect(picked, 'm');
    });

    testWidgets('длинные названия прокручиваются, выбранное видно', (
      tester,
    ) async {
      await pump(
        tester,
        textScale: 1.3,
        AppSegmentedControl<int>(
          options: const [
            ('Все', 0),
            ('Сила и выносливость, 12 недель', 1),
            ('Подготовка к полумарафону', 2),
          ],
          selected: 2,
          onSelected: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppSegmentsScrollRow), findsOneWidget);
      expect(
        find.text('Подготовка к полумарафону').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
