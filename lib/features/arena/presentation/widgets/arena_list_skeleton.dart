import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';

/// Скелетон табло: подзаголовок и карточки высотой с настоящие (с топ-3).
class ArenaListSkeleton extends StatelessWidget {
  const ArenaListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          // Как у табло: воздух сверху даёт сама крупная шапка.
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverList.separated(
            itemCount: 5,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => i == 0
                ? const SkeletonBox(
                    height: AppDimens.skeletonHeading,
                    radius: AppRadii.component,
                  )
                : const SkeletonBox(
                    height: AppDimens.skeletonArenaBoard,
                    radius: AppRadii.component,
                  ),
          ),
        ),
      ],
    );
  }
}
