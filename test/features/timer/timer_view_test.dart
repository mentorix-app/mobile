import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_view.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

import 'timer_fakes.dart';

void main() {
  const block = ProgramBlock(
    id: 'fran',
    type: BlockType.forTime,
    instruction: '21-15-9',
    rounds: 3,
    timeCapSec: 720,
    exercises: [ProgramExercise(id: 'e1', name: 'Thrusters', instruction: '43 kg')],
  );

  late FakeClock clock;
  late TimerCubit cubit;

  setUp(() {
    clock = FakeClock();
    cubit = TimerCubit(
      config: TimerConfig.fromBlock(block),
      store: FakeTimerStore(),
      feedback: FakeTimerFeedback(),
      screenAwake: FakeScreenAwake(),
      notifications: FakeTimerNotifications(),
      clock: clock,
      tickInterval: const Duration(days: 1),
    );
  });

  tearDown(() => cubit.close());

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    ValueChanged<TimerResult>? onFinished,
    Locale locale = const Locale('ru'),
  }) async {
    await cubit.init();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: cubit,
          child: TimerView(block: block, onFinished: onFinished),
        ),
      ),
    );
    await tester.pump();
    return AppLocalizations.of(tester.element(find.byType(TimerView)));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // Ленивый список: при крупном шрифте кнопка ещё не построена.
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.text(text));
    await tester.pump();
  }

  testWidgets('S-13: старт, раунды, «Финиш» отдаёт итог наружу', (tester) async {
    TimerResult? result;
    final l10n = await pump(tester, onFinished: (value) => result = value);
    expect(find.text('21-15-9'), findsOneWidget);
    expect(find.text('Thrusters'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);

    await tapText(tester, l10n.timerStart);
    expect(find.text(l10n.timerPause), findsOneWidget);

    clock.advance(const Duration(minutes: 7, seconds: 48));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('07:48'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    await tapText(tester, '1 / 3');
    expect(find.text('2 / 3'), findsOneWidget);

    await tapText(tester, l10n.timerFinish);
    await tapText(tester, l10n.timerResultSave);
    expect(result, const TimerResult(timeSec: 468, rounds: 2));
  });

  testWidgets('крупный шрифт и английский не ломают раскладку', (tester) async {
    tester.view.physicalSize = const Size(375, 667) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l10n = await pump(tester, locale: const Locale('en'));
    await tapText(tester, l10n.timerStart);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await cubit.pause(); // тикер кубита не должен пережить тест
  });
}
