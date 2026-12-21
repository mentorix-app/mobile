import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/widgets/app_skeleton.dart';

/// Скелетоны сохраняют размеры контента и используют общий пульс AppSkeleton.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadii.component,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AppSkeleton(width: width, height: height, radius: radius),
  );
}
