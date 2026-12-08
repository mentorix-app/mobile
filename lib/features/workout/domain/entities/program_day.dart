import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';

/// День недели программы.
class ProgramDay extends Equatable {
  const ProgramDay({
    required this.id,
    required this.dayKey,
    required this.dayNumber,
    this.blocks = const [],
  });

  /// Идентификатор строки; меняется при публикации, ключом отметок не служит.
  final String id;

  /// Стабильный идентификатор дня: по нему идут `completed_days` и отметка.
  /// Пустая строка — сервер ключ не прислал: день виден, но отметить его нельзя.
  final String dayKey;

  final int dayNumber;
  final List<ProgramBlock> blocks;

  /// День отдыха (D-31, R-11.4) — в нём нет блоков с упражнениями: пустой или
  /// только с заметками тренера. Не отмечается (сервер ответил бы 404
  /// `day_not_found`), не входит в «N из M» и не бывает «следующей тренировкой».
  bool get isRest => !blocks.any((block) => block.hasExercises);

  /// Тренировочный день: считается в прогрессе.
  bool get isTraining => !isRest;

  int get exerciseCount => blocks.fold(
    0,
    (sum, block) => sum + (block.isNote ? 0 : block.exercises.length),
  );

  /// Заметки тренера дня по порядку (F11).
  List<ProgramBlock> get notes => [
    for (final block in blocks)
      if (block.isNote && block.instruction.isNotEmpty) block,
  ];

  bool get hasTrainerNote => notes.isNotEmpty;

  /// Блоки с Ареной по порядку.
  List<ProgramBlock> get leaderboardBlocks => [
    for (final block in blocks)
      if (block.hasLeaderboard) block,
  ];

  bool get hasLeaderboard => leaderboardBlocks.isNotEmpty;

  /// Блоки тренировки (без заметок): «3 блока» в списке дней.
  int get trainingBlockCount => blocks.where((block) => !block.isNote).length;

  /// Можно ли отправить отметку: есть ключ и хотя бы одно упражнение. Страховка
  /// от дня, который сервер не примет (`day_not_found`).
  bool get canComplete => dayKey.isNotEmpty && exerciseCount > 0;

  /// Типы групповых блоков в порядке появления, без повторов. Одиночные
  /// упражнения (`single`) подписи типа не имеют и сюда не входят, заметки — тоже.
  List<BlockType> get groupTypes => [
    for (final type in {
      for (final block in blocks)
        if (!block.type.isSingle && !block.isNote) block.type,
    })
      type,
  ];

  @override
  List<Object?> get props => [id, dayKey, dayNumber, blocks];
}
