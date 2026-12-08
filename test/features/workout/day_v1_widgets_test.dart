import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_leaderboard.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/arena_block_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/arena_submitted_count.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_block_item.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_sheet.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_video_preview.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_note_sticker.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

import '../../helpers/workout_builders.dart';

class _FakeLauncher implements ExternalLinkLauncher {
  _FakeLauncher({this.result = true});

  final bool result;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

Future<void> pumpBody(WidgetTester tester, Widget child, {Locale locale = const Locale('en')}) async {
  tester.view
    ..physicalSize = const Size(402, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
}

DayBlockRef refFor(ProgramBlock block) => DayBlockRef(
  trainerId: 't',
  dayKey: 'k',
  weekNumber: 2,
  dayNumber: 3,
  block: block,
  dayCompleted: false,
  programVersionId: 'v',
);

final fran = ProgramBlock(
  id: 'fran',
  type: BlockType.forTime,
  rounds: 3,
  instruction: '21-15-9',
  exercises: [exercise('Thruster'), exercise('Pull-up')],
  leaderboard: const BlockLeaderboard(leaderboardId: 'lb', title: 'Fran', scoreType: 'time'),
);

void main() {
  group('карточка Арены (S-11, MOB-1.2)', () {
    testWidgets('без колбэков: чип, название, упражнения, кнопок нет', (tester) async {
      await pumpBody(
        tester,
        DayBlockItem(ref: refFor(fran), actions: const DayScreenActions(), trainerName: 'Алексей'),
      );

      expect(find.byType(ArenaBlockCard), findsOneWidget);
      expect(find.text('🏆 Arena'), findsOneWidget);
      expect(find.text('Fran'), findsOneWidget);
      expect(find.text('Thruster'), findsOneWidget);
      expect(find.text('Timer'), findsNothing);
      expect(find.text('Add result'), findsNothing);
    });

    testWidgets('колбэки получают блок, день и версию программы', (tester) async {
      final timer = <DayBlockRef>[];
      final submit = <DayBlockRef>[];
      await pumpBody(
        tester,
        DayBlockItem(
          ref: refFor(fran),
          trainerName: 'Алексей',
          actions: DayScreenActions(
            onOpenTimer: (_, ref) => timer.add(ref),
            onSubmitResult: (_, ref) => submit.add(ref),
            arenaStatusBuilder: (_, _) =>
                const ArenaSubmittedCount(submitted: 9, participants: 12),
          ),
        ),
      );

      expect(find.text('9 of 12 done'), findsOneWidget);
      await tester.tap(find.text('Timer'));
      await tester.tap(find.text('Add result'));
      await tester.pump();

      expect(timer.single.block.id, 'fran');
      expect(submit.single.block.leaderboard!.leaderboardId, 'lb');
      expect(submit.single.programVersionId, 'v');
      expect(submit.single.weekNumber, 2);
      expect(submit.single.dayNumber, 3);
    });

    testWidgets('Арена выключена (arena_enabled) — обычный блок', (tester) async {
      await pumpBody(
        tester,
        DayBlockItem(
          ref: refFor(fran),
          trainerName: '',
          actions: const DayScreenActions(showArena: false),
        ),
      );

      expect(find.byType(ArenaBlockCard), findsNothing);
      expect(find.byType(BlockCard), findsOneWidget);
    });

    testWidgets('таймер у обычного группового блока', (tester) async {
      final timer = <DayBlockRef>[];
      await pumpBody(
        tester,
        DayBlockItem(
          ref: refFor(block(BlockType.amrap, durationSec: 720)),
          trainerName: '',
          actions: DayScreenActions(onOpenTimer: (_, ref) => timer.add(ref)),
        ),
      );

      await tester.tap(find.text('Timer'));
      expect(timer.single.block.type, BlockType.amrap);
    });
  });

  group('заметка тренера (F11)', () {
    testWidgets('стикер с именем тренера, без таймера и Арены', (tester) async {
      await pumpBody(
        tester,
        DayBlockItem(
          ref: refFor(noteBlock('Сегодня без отказа')),
          trainerName: 'Алексей Смирнов',
          actions: DayScreenActions(
            onOpenTimer: (_, _) {},
            onSubmitResult: (_, _) {},
          ),
        ),
        locale: const Locale('ru'),
      );

      expect(find.byType(TrainerNoteSticker), findsOneWidget);
      expect(find.text('Алексей Смирнов · заметка тренера'), findsOneWidget);
      expect(find.text('Сегодня без отказа'), findsOneWidget);
      expect(find.text('АС'), findsOneWidget);
      expect(find.text('Таймер'), findsNothing);
    });
  });

  group('лист упражнения (S-12)', () {
    const thruster = ProgramExercise(
      id: 'e',
      name: 'Thruster',
      reps: '21-15-9',
      instruction: '43 kg',
      description: 'Front squat into press',
      videoUrl: null,
    );

    testWidgets('без видео — без плеера и без кнопки YouTube (AC-0.2)', (tester) async {
      await pumpBody(
        tester,
        ExerciseSheet(exercise: thruster, block: fran, trainerName: 'Алексей'),
      );

      expect(find.byType(ExerciseVideoPreview), findsNothing);
      expect(find.text('Open in YouTube'), findsNothing);
      expect(find.text('Thruster'), findsOneWidget);
      expect(find.text('Front squat into press'), findsOneWidget);
      expect(find.text('43 kg'), findsOneWidget);
      expect(find.text("Coach's instructions"), findsOneWidget);
    });

    testWidgets('с видео: превью и «Открыть в YouTube» открывают ссылку', (tester) async {
      final launcher = _FakeLauncher();
      final video = Uri.parse('https://youtu.be/abc');
      await pumpBody(
        tester,
        ExerciseSheet(
          exercise: ProgramExercise(id: 'e', name: 'Thruster', videoUrl: video),
          block: fran,
          trainerName: '',
          launcher: launcher,
        ),
      );

      expect(find.byType(ExerciseVideoPreview), findsOneWidget);
      await tester.tap(find.text('Open in YouTube'));
      await tester.tap(find.byType(ExerciseVideoPreview));
      await tester.pump();

      expect(launcher.opened, [video, video]);
    });

    test('YouTube узнаётся по хосту', () {
      expect(ExerciseSheet.isYoutube(Uri.parse('https://www.youtube.com/watch?v=1')), isTrue);
      expect(ExerciseSheet.isYoutube(Uri.parse('https://youtu.be/1')), isTrue);
      expect(ExerciseSheet.isYoutube(Uri.parse('https://vimeo.com/1')), isFalse);
      expect(ExerciseSheet.isYoutube(Uri.parse('https://notyoutube.com/1')), isFalse);
    });
  });
}
