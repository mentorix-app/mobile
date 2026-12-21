import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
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
              SkeletonBox(
                width: AppDimens.skeletonWidthMd,
                height: AppDimens.skeletonTitle,
              ),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(
                width: AppDimens.skeletonWidthLg,
                height: AppDimens.skeletonLine,
              ),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(height: AppDimens.skeletonHero, radius: AppRadii.component),
              SizedBox(height: AppSpacing.lg),
              SkeletonBox(height: AppDimens.skeletonRow),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonRow),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonRow),
            ],
          ),
        ),
      ],
    );
  }
}
