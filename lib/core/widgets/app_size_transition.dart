import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';

/// Блок, который меняет высоту: скелетон → данные, появился или пропал. Соседи
/// под ним съезжают плавно, а не прыгают.
class AppSizeTransition extends StatelessWidget {
  const AppSizeTransition({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: AppMotion.of(context, AppMotion.short),
    curve: AppMotion.settle,
    alignment: Alignment.topCenter,
    // Наклонённый стикер выходит за свои границы.
    clipBehavior: Clip.none,
    child: child,
  );
}
