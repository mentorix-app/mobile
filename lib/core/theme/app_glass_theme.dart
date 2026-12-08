import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_light_colors.dart';

/// Тема Liquid Glass для всего приложения (`LiquidGlassWidgets.wrap` в
/// `main.dart`). Параметры стекла перенесены из Addicted Gym — там подобраны
/// так, чтобы в светлой теме у стекла был виден край; цвет подложки — наш
/// токен `background`. Тёмная тема — значения пакета по умолчанию.
abstract final class AppGlassTheme {
  static final data = GlassThemeData(
    light: GlassThemeVariant(
      settings: GlassThemeSettings(
        glassColor: AppLightColors.background.withValues(alpha: 0.53),
        saturation: 2.1,
        blur: 0.6,
        blurWeight: 0.8,
        frost: 14,
        frostOpacity: 0.73,
        frostClamp: 0.4,
        frostWeight: 2.0,
        thickness: 32,
        refractiveIndex: 1.24,
        lensModel: GlassLensModel.paraxial,
        lightAngle: 1.5707963267948966,
        lightIntensity: 0,
        ambientStrength: 0,
        fresnelStrength: 0,
        chromaticAberration: 0,
        edgeAbsorption: 0.035,
        rimLight: 1,
        bodyShade: 0,
        shadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 7),
          ),
        ],
        rimShade: 1.0,
        rimShadeEnds: 1.0,
      ),
      glowColors: GlassGlowColors.fallback,
    ),
  );
}
