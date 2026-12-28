import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_alert_dialog.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/core/widgets/app_loader.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/app_text_field.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_menu.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required ThemeData theme,
    double scale = 2,
  }) async {
    tester.view
      ..physicalSize = const Size(320, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SafeArea(child: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    group(theme.brightness.name, () {
      testWidgets('матовая кнопка, disabled и loading', (tester) async {
        var taps = 0;
        await pump(
          tester,
          Column(
            children: [
              AppButton(label: 'Сохранить тренировку', onPressed: () => taps++),
              const AppButton(label: 'Недоступно'),
              AppButton(
                label: 'Загрузка',
                isLoading: true,
                onPressed: () => taps++,
              ),
            ],
          ),
          theme: theme,
        );
        final active = find.widgetWithText(AppButton, 'Сохранить тренировку');
        final ink = tester.widget<Ink>(
          find.descendant(of: active, matching: find.byType(Ink)),
        );
        final decoration = ink.decoration! as BoxDecoration;
        expect(decoration.color, theme.extension<AppThemeExtension>()!.card);
        expect(
          decoration.borderRadius,
          BorderRadius.circular(AppRadii.component),
        );
        await tester.tap(active);
        await tester.tap(find.text('Недоступно'));
        await tester.tap(find.text('Загрузка'));
        expect(taps, 1);
        expect(find.byType(AppLoader), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('кнопки любой высоты используют радиус карточки', (
        tester,
      ) async {
        const heights = [
          AppDimens.buttonHeight,
          AppDimens.buttonHeightMd,
          AppDimens.buttonHeightCompact,
          AppDimens.buttonHeightSm,
        ];
        await pump(
          tester,
          Column(
            children: [
              for (final height in heights)
                AppButton(label: 'Action', height: height, onPressed: () {}),
            ],
          ),
          theme: theme,
          scale: 1,
        );
        final radius =
            (theme.cardTheme.shape! as RoundedRectangleBorder).borderRadius;
        expect(radius, BorderRadius.circular(AppRadii.component));
        final buttons = find.byType(AppButton);
        expect(buttons, findsNWidgets(heights.length));
        for (var i = 0; i < heights.length; i++) {
          final ink = tester.widget<Ink>(
            find.descendant(of: buttons.at(i), matching: find.byType(Ink)),
          );
          expect((ink.decoration! as BoxDecoration).borderRadius, radius);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('поле матовое, фокус и ошибка из темы', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await pump(
          tester,
          AppTextField(
            hint: 'Имя',
            controller: controller,
            errorText: 'Проверьте значение',
          ),
          theme: theme,
        );
        final input = tester.widget<TextField>(find.byType(TextField));
        final decoration = input.decoration!;
        final tokens = theme.extension<AppThemeExtension>()!;
        expect(decoration.filled, isTrue);
        expect(decoration.fillColor, tokens.muted);
        expect(
          (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
          tokens.primary,
        );
        expect(
          (decoration.errorBorder! as OutlineInputBorder).borderSide.color,
          tokens.destructive,
        );
        await tester.enterText(find.byType(TextField), 'Азиз');
        expect(controller.text, 'Азиз');
        expect(tester.takeException(), isNull);
      });

      testWidgets('подтверждение прокручивается и возвращает true', (
        tester,
      ) async {
        bool? result;
        await pump(
          tester,
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () async {
                result = await AppConfirmDialog.show(
                  context,
                  title: 'Удалить аккаунт?',
                  content:
                      'Подтвердите удаление аккаунта. Это действие нельзя отменить.',
                  confirmLabel: 'Удалить аккаунт',
                  destructive: true,
                );
              },
            ),
          ),
          theme: theme,
        );
        await tester.tap(find.text('Открыть'));
        await tester.pumpAndSettle();
        expect(find.byType(AppAlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Удалить аккаунт'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });

      testWidgets('профиль на 320 px: Health скрыт, действия доступны', (
        tester,
      ) async {
        var settings = false;
        var telegram = false;
        await pump(
          tester,
          ProfileMenu(
            telegramLinked: false,
            showHealth: false,
            isIos: true,
            onSettings: () => settings = true,
            onLinkTelegram: () => telegram = true,
          ),
          theme: theme,
        );
        final l10n = AppLocalizations.of(
          tester.element(find.byType(ProfileMenu)),
        );
        expect(find.text(l10n.profileHealthSharing), findsNothing);
        await tester.tap(find.text(l10n.settingsOpenAction));
        await tester.tap(find.text(l10n.profileTelegramLinkAction));
        expect(settings, isTrue);
        expect(telegram, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('уведомление инверсное к теме, вид события — иконкой', (
        tester,
      ) async {
        await pump(
          tester,
          Builder(
            builder: (context) => AppButton(
              label: 'Показать',
              onPressed: () => AppSnackBar.showSuccess(context, 'Сохранено'),
            ),
          ),
          theme: theme,
        );
        await tester.tap(find.text('Показать'));
        await tester.pumpAndSettle();

        final tokens = theme.extension<AppThemeExtension>()!;
        final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(snackBar.backgroundColor, tokens.foreground);
        expect(
          tester.widget<Text>(find.text('Сохранено')).style?.color,
          tokens.background,
        );
        expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      });
    });
  }
}
