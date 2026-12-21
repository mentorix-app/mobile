import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/generated/assets.dart';

/// Локальный индикатор AG, тонированный темой Mentorix.
/// Для загрузки целого экрана используются скелетоны.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.size = AppDimens.iconLg, this.color});

  final double size;
  final Color? color;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _controller,
    child: Image.asset(
      Assets.iconsSpinner,
      width: widget.size,
      height: widget.size,
      color: widget.color ?? context.themeExt.primary,
      excludeFromSemantics: true,
    ),
  );
}
