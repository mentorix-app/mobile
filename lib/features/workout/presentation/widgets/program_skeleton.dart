import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон программы: шапка и три карточки дней. Не прокручивается и не
/// обновляется — пока идёт первая загрузка, тянуть нечего.
class ProgramSkeleton extends StatelessWidget {
  const ProgramSkeleton({super.key});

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
              SkeletonBox(width: AppDimens.skeletonWidthSm, height: AppDimens.skeletonLine),
              SizedBox(height: AppSpacing.lg),
              SkeletonBox(width: AppDimens.skeletonWidthMd, height: AppDimens.skeletonLine),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.progressBar, radius: AppRadii.sm),
              SizedBox(height: AppSpacing.xl),
              SkeletonBox(height: AppDimens.skeletonCardSm, radius: AppRadii.component),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonCardSm, radius: AppRadii.component),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: AppDimens.skeletonCardSm, radius: AppRadii.component),
            ],
          ),
        ),
      ],
    );
  }
}
