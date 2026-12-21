import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон табло: фильтр и четыре карточки высотой с настоящие.
class ArenaListSkeleton extends StatelessWidget {
  const ArenaListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList.separated(
            itemCount: 5,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => i == 0
                ? const SkeletonBox(
                    height: AppDimens.skeletonChip,
                    radius: AppRadii.component,
                  )
                : const SkeletonBox(
                    height: AppDimens.skeletonCardLg,
                    radius: AppRadii.component,
                  ),
          ),
        ),
      ],
    );
  }
}
