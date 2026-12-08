import 'package:flutter/material.dart';
import 'package:mentorix_app/features/workout/presentation/theme/program_palette.dart';

/// Аватар тренера без фото: инициалы на `brand-navy` (раздел 5 спеки). Фото
/// тренера в ответе программы нет — только имя.
class TrainerAvatar extends StatelessWidget {
  const TrainerAvatar({super.key, required this.name, this.size = 30});

  final String name;
  final double size;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: ProgramPalette.navy,
          shape: BoxShape.circle,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              initials(name),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: ProgramPalette.onNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
