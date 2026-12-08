import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_view.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

import 'timer_fakes.dart';

/// S-13 по режимам в светлой и тёмной теме, на ru (самая длинная локаль),
/// узкий экран и крупный шрифт: до старта, на ходу и в итоге — без переполнений.
void main() {
  const exercises = [
    ProgramExercise(
      id: 'e1',
      name: 'Burpees',
      nameRu: 'Бёрпи через гриф с прыжком',
      reps: '10',
      instruction: 'в своём темпе, без остановок',
    ),
  ];
  final blocks = <String, ProgramBlock>{
    'AMRAP': const ProgramBlock(
      id: 'amrap',
      type: BlockType.amrap,
      durationSec: 600,
      instruction: 'Как можно больше раундов',
      exercises: exercises,
    ),
    'EMOM': const ProgramBlock(
      id: 'emom',
      type: BlockType.emom,
      rounds: 12,
      exercises: exercises,
    ),
    'Intervals': const ProgramBlock(
      id: 'intervals',
      type: BlockType.intervals,
      rounds: 8,
      workSec: 20,
      restSec: 10,
      exercises: exercises,
    ),
    'отдых': const ProgramBlock(id: 'rest', type: BlockType.strength),
  };
  final themes = {'светлая': AppTheme.light, 'тёмная': AppTheme.dark};

  for (final MapEntry(key: name, value: block) in blocks.entries) {
    for (final MapEntry(key: themeName, value: theme) in themes.entries) {
      testWidgets('$name, $themeName тема, ru: без переполнений', (tester) async {
        tester.view.physicalSize = const Size(375, 667) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final clock = FakeClock();
        final cubit = TimerCubit(
          config: TimerConfig.fromBlock(block),
          store: FakeTimerStore(),
          feedback: FakeTimerFeedback(),
          screenAwake: FakeScreenAwake(),
          notifications: FakeTimerNotifications(),
          clock: clock,
          tickInterval: const Duration(days: 1),
        );
        addTearDown(cubit.close);
        await cubit.init();

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider.value(
              value: cubit,
              child: TimerView(block: block, onFinished: (_) {}),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'до старта');

        await cubit.start();
        clock.advance(const Duration(seconds: 25));
        cubit.tick();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'на ходу');

        clock.advance(const Duration(hours: 1));
        cubit.tick();
        await tester.pump(const Duration(milliseconds: 200));
        // Режимы без конца (EMOM без раундов) — «Финиш» вручную.
        await cubit.finish();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'итог');
      });
    }
  }
}
