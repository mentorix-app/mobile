import 'package:equatable/equatable.dart';

/// Упражнение в блоке дня. Видео, превью и описание — из каталога упражнений
/// (BE-0.1); любого из них может не быть.
class ProgramExercise extends Equatable {
  const ProgramExercise({
    required this.id,
    required this.name,
    this.nameRu = '',
    this.sets,
    this.reps,
    this.instruction = '',
    this.videoUrl,
    this.previewImageUrl,
    this.description = '',
    this.descriptionRu = '',
  });

  final String id;

  /// `exercise_name`: заполнено всегда.
  final String name;

  /// `exercise_name_ru`: может быть пустым, тогда показывается [name].
  final String nameRu;

  /// Строки вида `3`, `5/4`, `8-12`; `null` — не задано. Смысл зависит от типа
  /// блока: в EMOM это число раундов или минут, а не подходов.
  final String? sets;
  final String? reps;

  /// Вес, отдых, единицы («15 cal») — тренер пишет только здесь. Пусто — не
  /// показывается.
  final String instruction;

  /// Ссылка на видео техники (`video_url`), только `http`/`https`; `null` — видео
  /// нет, лист упражнения без плеера (AC-0.2).
  final Uri? videoUrl;

  /// Превью (`preview_image_url`), только `http`/`https`; `null` — плейсхолдер.
  final Uri? previewImageUrl;

  /// Описание техники из каталога: `description` и `description_ru`. Пусто — не
  /// показывается.
  final String description;
  final String descriptionRu;

  @override
  List<Object?> get props => [
    id,
    name,
    nameRu,
    sets,
    reps,
    instruction,
    videoUrl,
    previewImageUrl,
    description,
    descriptionRu,
  ];
}
