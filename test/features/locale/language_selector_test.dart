import '../../helpers/app_config_fakes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/app.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/locale/data/repositories/locale_repository_impl.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/language_section.dart';
import 'package:mentorix_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  /// Приложение целиком с одним экраном выбора языка. [system] — язык телефона.
  Future<void> pumpSelector(
    WidgetTester tester, {
    Map<String, Object> stored = const {},
    Locale system = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues(stored);
    prefs = await SharedPreferences.getInstance();
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [system];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(ThemeRepositoryImpl(prefs))),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(LocaleRepositoryImpl(prefs))),
          BlocProvider(create: (_) => testAppConfigCubit()),
        ],
        child: MentorixApp(
          router: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const Scaffold(
                  body: SafeArea(child: SingleChildScrollView(child: LanguageSection())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Выбранный вариант переключателя (`AppSegmentedControl`).
  bool isSelected(WidgetTester tester, String label) {
    final code = {'System': '', 'Системный': '', 'Русский': 'ru', 'English': 'en'}[label]!;
    final button = tester.widget<AppSegmentedControl<String>>(
      find.byType(AppSegmentedControl<String>),
    );
    return button.selected == code;
  }

  testWidgets('три варианта; названия языков на своих языках', (tester) async {
    await pumpSelector(tester);

    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('системный русский: «Системный», «Русский» и «English» без перевода', (tester) async {
    await pumpSelector(tester, system: const Locale('ru'));

    expect(find.text('ЯЗЫК'), findsOneWidget);
    expect(find.text('Системный'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('по умолчанию выбран «Системный»', (tester) async {
    await pumpSelector(tester);

    expect(isSelected(tester, 'System'), isTrue);
    expect(isSelected(tester, 'Русский'), isFalse);
    expect(isSelected(tester, 'English'), isFalse);
  });

  testWidgets('«Русский»: экран сразу на русском, выбор сохранён', (tester) async {
    await pumpSelector(tester);

    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(find.text('ЯЗЫК'), findsOneWidget);
    expect(find.text('Системный'), findsOneWidget);
    expect(isSelected(tester, 'Русский'), isTrue);
    expect(prefs.getString(StorageKeys.localeMode), 'ru');
  });

  testWidgets('«English» при русском телефоне', (tester) async {
    await pumpSelector(tester, system: const Locale('ru'));

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(isSelected(tester, 'English'), isTrue);
    expect(prefs.getString(StorageKeys.localeMode), 'en');
  });

  testWidgets('«Системный» возвращает язык телефона', (tester) async {
    await pumpSelector(tester, system: const Locale('ru'), stored: {StorageKeys.localeMode: 'en'});
    expect(find.text('LANGUAGE'), findsOneWidget);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();

    expect(find.text('ЯЗЫК'), findsOneWidget);
    expect(prefs.getString(StorageKeys.localeMode), 'system');
  });

  testWidgets('неподдерживаемый язык телефона — английский', (tester) async {
    await pumpSelector(tester, system: const Locale('de'));

    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(isSelected(tester, 'System'), isTrue);
  });

  testWidgets('сохранённый язык виден с первого кадра, телефон на другом языке', (tester) async {
    await pumpSelector(tester, system: const Locale('en'), stored: {StorageKeys.localeMode: 'ru'});

    expect(find.text('ЯЗЫК'), findsOneWidget);
    expect(isSelected(tester, 'Русский'), isTrue);
  });

  for (final locale in const [Locale('ru'), Locale('en')]) {
    testWidgets('320 px, шрифт ×2, ${locale.languageCode}: без переполнения', (tester) async {
      await pumpSelector(tester, system: locale, size: const Size(320, 568), textScale: 2);

      expect(tester.takeException(), isNull);
    });
  }
}
