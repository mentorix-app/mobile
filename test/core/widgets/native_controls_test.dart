import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/core/widgets/app_date_picker.dart';
import 'package:mentorix_app/core/widgets/app_loader.dart';
import 'package:mentorix_app/core/widgets/app_switch.dart';
import 'package:mentorix_app/core/widgets/app_time_row.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_input.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Элементы, которые на iOS и Android рисуются по-своему.
void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required TargetPlatform platform,
    Locale locale = const Locale('ru'),
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light.copyWith(platform: platform),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  for (final ios in [true, false]) {
    final platform = ios ? TargetPlatform.iOS : TargetPlatform.android;

    group(platform.name, () {
      testWidgets('переключатель и индикатор', (tester) async {
        await pump(
          tester,
          platform: platform,
          Column(
            children: [
              AppSwitch(value: true, onChanged: (_) {}, semanticLabel: 'a'),
              const AppLoader(),
            ],
          ),
        );
        expect(
          find.byType(CupertinoSwitch),
          ios ? findsOneWidget : findsNothing,
        );
        expect(find.byType(Switch), ios ? findsNothing : findsOneWidget);
        expect(
          find.byType(CupertinoActivityIndicator),
          ios ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(CircularProgressIndicator),
          ios ? findsNothing : findsOneWidget,
        );
      });

      testWidgets('время напоминания', (tester) async {
        (int, int)? picked;
        await pump(
          tester,
          platform: platform,
          AppTimeRow(
            label: 'Время',
            hour: 18,
            minute: 30,
            onChanged: (h, m) => picked = (h, m),
          ),
        );
        expect(find.text('18:30'), findsOneWidget);
        await tester.tap(find.text('18:30'));
        await tester.pumpAndSettle();

        if (ios) {
          expect(find.byType(CupertinoDatePicker), findsOneWidget);
          expect(find.byType(TimePickerDialog), findsNothing);
          await tester.drag(find.text('18').last, const Offset(0, -50));
          await tester.pumpAndSettle();
          expect(picked, (19, 30));
          await tester.tap(find.text('18:30'));
          await tester.pumpAndSettle();
          expect(find.byType(CupertinoDatePicker), findsNothing);
        } else {
          expect(find.byType(TimePickerDialog), findsOneWidget);
          await tester.tap(find.text('ОК'));
          await tester.pumpAndSettle();
          expect(picked, (18, 30));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('выбор даты', (tester) async {
        DateTime? picked;
        await pump(
          tester,
          platform: platform,
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await AppDatePicker.show(
                context,
                title: 'Выбрать дату',
                initialDate: DateTime(2026, 12, 20),
                firstDate: DateTime(2021),
                lastDate: DateTime(2026, 12, 27),
              ),
              child: const Text('open'),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(
          find.byType(CupertinoDatePicker),
          ios ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(DatePickerDialog),
          ios ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.text(ios ? 'Готово' : 'ОК'));
        await tester.pumpAndSettle();
        expect(picked, DateTime(2026, 12, 20));
      });

      testWidgets('время комплекса Арены', (tester) async {
        final time = ValueNotifier<int>(7 * 60 + 5);
        addTearDown(time.dispose);
        await pump(
          tester,
          platform: platform,
          ArenaTimeInput(timeSec: time, maxMinutes: 20),
        );
        if (ios) {
          expect(find.byType(CupertinoPicker), findsNWidgets(2));
          await tester.drag(find.text('07').first, const Offset(0, -44));
          await tester.pumpAndSettle();
          expect(time.value, 8 * 60 + 5);
        } else {
          final fields = find.byType(TextField);
          expect(fields, findsNWidgets(2));
          await tester.enterText(fields.first, '12');
          await tester.enterText(fields.last, '40');
          expect(time.value, 12 * 60 + 40);
          // Больше 59 секунд и больше капа не ввести.
          await tester.enterText(fields.last, '75');
          await tester.enterText(fields.first, '21');
          expect(time.value, 12 * 60 + 40);
          await tester.enterText(fields.last, '');
          expect(time.value, 12 * 60);
        }
        expect(tester.takeException(), isNull);
      });
    });
  }
}
