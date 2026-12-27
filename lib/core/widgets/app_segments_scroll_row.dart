import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_segment.dart';

/// `AppSegmentedControl`, когда подписи не помещаются в равные доли: варианты по
/// ширине подписи, прокрутка вбок, выбранный всегда на виду.
class AppSegmentsScrollRow extends StatefulWidget {
  const AppSegmentsScrollRow({
    super.key,
    required this.labels,
    required this.index,
    required this.onTap,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  State<AppSegmentsScrollRow> createState() => _AppSegmentsScrollRowState();
}

class _AppSegmentsScrollRowState extends State<AppSegmentsScrollRow> {
  final _keys = <int, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _reveal(animate: false);
  }

  @override
  void didUpdateWidget(AppSegmentsScrollRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _reveal(animate: true);
  }

  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final segment = _keys[widget.index]?.currentContext;
      if (!mounted || segment == null) return;
      Scrollable.ensureVisible(
        segment,
        alignment: 0.5,
        duration: animate
            ? AppMotion.of(context, AppMotion.short)
            : Duration.zero,
        curve: AppMotion.settle,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, label) in widget.labels.indexed)
          AnimatedContainer(
            key: _keys.putIfAbsent(i, GlobalKey.new),
            duration: AppMotion.of(context, AppMotion.quick),
            decoration: BoxDecoration(
              color: i == widget.index
                  ? context.themeExt.primary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: AppSegment(
              label: label,
              chosen: i == widget.index,
              onTap: () => widget.onTap(i),
              padding: AppSpacing.md,
            ),
          ),
      ],
    ),
  );
}
