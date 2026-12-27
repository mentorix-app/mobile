import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/core/widgets/app_sheet.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_cubit.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_editor_sheet.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

import '../../helpers/fake_stickers_data_source.dart';

void main() {
  testWidgets('редактор стикера открывается матовым листом и принимает текст', (
    tester,
  ) async {
    final repo = StickersRepositoryImpl(
      dataSource: FakeStickersDataSource(initial: const {}, latency: Duration.zero),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => Directionality(
          textDirection: TextDirection.ltr,
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => AppSheet.show<void>(
              context,
              builder: (_) => BlocProvider(
                create: (_) => StickerEditorCubit(
                  repository: repo,
                  date: DateTime(2026, 12, 12),
                ),
                child: const StickerEditorSheet(initialText: ''),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'Бег 8 км');
    expect(find.text('Бег 8 км'), findsOneWidget);
  });
}
