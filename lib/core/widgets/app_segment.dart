import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';

/// Один вариант [AppSegmentedControl]: зона нажатия и подпись, цвет которой
/// меняется вместе с переездом плашки.
class AppSegment extends StatelessWidget {
  const AppSegment({
    super.key,
    required this.label,
    required this.chosen,
    required this.onTap,
    this.padding = AppSpacing.xs,
  });

  final String label;
  final bool chosen;
  final VoidCallback onTap;
  final double padding;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    inMutuallyExclusiveGroup: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimens.segmentHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Center(
            widthFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.of(context, AppMotion.quick),
                style:
                    AppSegmentedControl.labelStyle(context, chosen: chosen) ??
                    const TextStyle(),
                child: Text(label, maxLines: 1),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
