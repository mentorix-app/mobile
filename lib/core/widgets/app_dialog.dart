import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';

/// Показ диалога на стекле (`GlassDialog`): затемнение, появление с лёгким
/// масштабом; при «Уменьшении движения» — без анимации. Из Addicted Gym.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Theme.of(
      context,
    ).colorScheme.scrim.withValues(alpha: AppOpacity.scrim),
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, _, _) => Material(
      type: MaterialType.transparency,
      child: builder(dialogContext),
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(begin: 0.9, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn,
          ),
        ),
        child: child,
      ),
    ),
  );
}
