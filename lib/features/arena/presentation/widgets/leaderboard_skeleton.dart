import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон рейтинга: шапка, подиум и строки высотой с настоящие.
class LeaderboardSkeleton extends StatelessWidget {
  const LeaderboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList.list(
            children: const [
              SkeletonBox(width: 160, height: 28),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(width: 220, height: 14),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(height: 180, radius: AppRadii.xl),
              SizedBox(height: AppSpacing.lg),
              SkeletonBox(height: 48),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: 48),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: 48),
            ],
          ),
        ),
      ],
    );
  }
}
