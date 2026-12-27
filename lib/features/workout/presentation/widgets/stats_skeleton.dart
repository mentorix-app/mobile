import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон статистики: заголовок раздела, карточка и две записи. Не прокручивается.
class StatsSkeleton extends StatelessWidget {
  const StatsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList.list(
            children: const [
              SkeletonBox(width: AppDimens.skeletonWidthMd, height: AppDimens.skeletonHeading),
              SizedBox(height: AppSpacing.md),
              SkeletonBox(height: AppDimens.skeletonCardLg, radius: AppRadii.component),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(width: AppDimens.skeletonWidthLg, height: AppDimens.skeletonHeading),
              SizedBox(height: AppSpacing.md),
              SkeletonBox(width: AppDimens.skeletonWidthMd, height: AppDimens.skeletonText),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonRow, radius: AppRadii.component),
              SizedBox(height: AppSpacing.lg),
              SkeletonBox(width: AppDimens.skeletonWidthMd, height: AppDimens.skeletonText),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonRow, radius: AppRadii.component),
            ],
          ),
        ),
      ],
    );
  }
}
