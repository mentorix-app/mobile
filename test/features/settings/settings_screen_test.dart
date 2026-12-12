import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/locale/data/repositories/locale_repository_impl.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/about_section.dart';
import 'package:mentorix_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_external_link_launcher.dart';

void main() {
  Future<FakeExternalLinkLauncher> pump(
    WidgetTester tester, {
    required Locale locale,
    required Brightness brightness,
    required TargetPlatform platform,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final launcher = FakeExternalLinkLauncher();
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final base = brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(ThemeRepositoryImpl(prefs))),
          BlocProvider(create: (_) => LocaleCubit(LocaleRepositoryImpl(prefs))),
        ],
        child: MaterialApp(
          theme: base.copyWith(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: SettingsScreen(
            info: const AppInfo(version: '1.0.0', buildNumber: '4'),
            launcher: launcher,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return launcher;
  }

  for (final brightness in Brightness.values) {
    for (final locale in const [Locale('ru'), Locale('en')]) {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        testWidgets(
          '320 px, шрифт ×2: $brightness, $locale, $platform — без переполнения',
          (tester) async {
            await pump(
              tester,
              locale: locale,
              brightness: brightness,
              platform: platform,
              textScale: 2,
            );
            expect(tester.takeException(), isNull);
            expect(find.text('1.0.0 (4)'), findsOneWidget);
          },
        );
      }
    }
  }

  testWidgets('адрес сайта не задан в сборке: ссылка не открывается, есть сообщение', (
    tester,
  ) async {
    final launcher = await pump(
      tester,
      locale: const Locale('ru'),
      brightness: Brightness.light,
      platform: TargetPlatform.iOS,
    );

    await tester.ensureVisible(find.text('Политика конфиденциальности'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Политика конфиденциальности'));
    await tester.pump();

    expect(launcher.opened, isEmpty);
    expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
  });

  test('legalUri: язык интерфейса в пути, не русский — английский', () {
    final base = Uri.parse('https://dashboard.test/');
    expect(AboutSection.legalUri('privacy', 'ru', base: base).toString(),
        'https://dashboard.test/ru/privacy');
    expect(AboutSection.legalUri('terms', 'de', base: base).toString(),
        'https://dashboard.test/en/terms');
  });
}
