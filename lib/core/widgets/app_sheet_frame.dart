import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';

/// Содержимое листа [AppSheet]: боковые поля экрана, место под клавиатуру и
/// индикатор «домой». [header] закреплён под ручкой, остальное прокручивается,
/// когда не помещается (маленький телефон, крупный шрифт, клавиатура). Из
/// Addicted Gym (`AppSheetFrame`).
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, required this.child, this.header});

  final Widget child;

  /// Обычно `AppSheetHeader`.
  final Widget? header;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header case final header?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: header,
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}
