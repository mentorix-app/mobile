import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/presentation/widgets/next_workout_card.dart';

/// Карусель карточек, когда тренеров несколько: соседняя карточка выглядывает
/// справа, чтобы было видно, что листается.
class NextWorkoutCarousel extends StatefulWidget {
  const NextWorkoutCarousel({super.key, required this.items});

  final List<NextWorkout> items;

  @override
  State<NextWorkoutCarousel> createState() => _NextWorkoutCarouselState();
}

class _NextWorkoutCarouselState extends State<NextWorkoutCarousel> {
  final _controller = PageController(viewportFraction: 0.92);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: _controller,
    padEnds: false,
    itemCount: widget.items.length,
    itemBuilder: (context, index) => Padding(
      key: ValueKey(widget.items[index].trainerId),
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: NextWorkoutCard(item: widget.items[index]),
    ),
  );
}
