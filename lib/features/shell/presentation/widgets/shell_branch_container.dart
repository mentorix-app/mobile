import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';

/// Вкладки оболочки: видна одна, остальные живут за кадром со своим стеком и
/// прокруткой, как у `StatefulShellRoute.indexedStack`. При смене вкладки новая
/// проявляется с коротким сдвигом **в сторону нажатия**: правее текущей —
/// приезжает справа, левее — слева, вслед за пилюлей индикатора в панели.
/// При «Уменьшении движения» смена мгновенная.
class ShellBranchContainer extends StatefulWidget {
  const ShellBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  /// Сдвиг новой вкладки в долях ширины экрана.
  static const shift = 0.04;

  @override
  State<ShellBranchContainer> createState() => _ShellBranchContainerState();
}

class _ShellBranchContainerState extends State<ShellBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.short,
    value: 1,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.settle,
  );
  late Animation<Offset> _offset = _offsetFrom(0);

  Animation<Offset> _offsetFrom(double dx) =>
      Tween(begin: Offset(dx, 0), end: Offset.zero).animate(_curve);

  @override
  void didUpdateWidget(ShellBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
      return;
    }
    _offset = _offsetFrom(
      widget.currentIndex > oldWidget.currentIndex
          ? ShellBranchContainer.shift
          : -ShellBranchContainer.shift,
    );
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: _offset,
      child: IndexedStack(
        index: widget.currentIndex,
        children: [
          for (final (index, child) in widget.children.indexed)
            Offstage(
              offstage: index != widget.currentIndex,
              child: TickerMode(
                enabled: index == widget.currentIndex,
                child: child,
              ),
            ),
        ],
      ),
    ),
  );
}
