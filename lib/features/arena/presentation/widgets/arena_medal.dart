import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';

/// Кружок с местом: золото, серебро, бронза для 1–3, остальные — `muted`.
class ArenaMedal extends StatelessWidget {
  const ArenaMedal({super.key, required this.rank, this.size = 24});

  final int rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final medal = ArenaPalette.medal(rank);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: medal ?? ext.muted,
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: size * 0.48,
              fontWeight: FontWeight.w700,
              color: medal != null ? ArenaPalette.onMedal : ext.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
