import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон дня: упражнение без группы и карточка блока. Не прокручивается.
class DaySkeleton extends StatelessWidget {
  const DaySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList.list(
            children: const [
              SkeletonBox(width: AppDimens.skeletonWidthLg, height: AppDimens.skeletonHeading),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(width: AppDimens.skeletonWidthSm, height: AppDimens.skeletonChip),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(height: AppDimens.skeletonHero, radius: AppRadii.component),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(width: AppDimens.skeletonWidthMd, height: AppDimens.skeletonHeading),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(width: AppDimens.skeletonWidthSm, height: AppDimens.skeletonChip),
            ],
          ),
        ),
      ],
    );
  }
}
