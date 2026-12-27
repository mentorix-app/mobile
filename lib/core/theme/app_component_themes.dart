import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Темы компонентов Material: стиль shadcn из токенов `globals.css` и `AppRadii`.
///
/// Своих цветов и размеров здесь нет: цвет — только из [AppThemeExtension],
/// радиусы — из [AppRadii], отступы — из [AppSpacing]. Брендовых цветов логотипа
/// интерфейс не использует (`BRAND.md`).
abstract final class AppComponentThemes {
  /// Минимальный размер системных кнопок: область нажатия ≥ 48. Экраны ими не
  /// пользуются (для них `AppButton`), тема — для диалогов самой системы.
  static const _buttonSize = Size(
    AppDimens.buttonHeightMd,
    AppDimens.buttonHeightMd,
  );

  static AppBarTheme appBar(AppThemeExtension t, TextTheme text) => AppBarTheme(
    backgroundColor: t.background,
    foregroundColor: t.foreground,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    // Как у свёрнутой крупной шапки (`LargeTitleSliverAppBar`).
    centerTitle: true,
    titleTextStyle: text.titleLarge,
  );

  /// Поле ввода: контур `input`, при фокусе — `primary`. `ring` (`#A1A1A1`) на
  /// белом даёт 2.6:1, меньше 3:1 для элементов, а `primary` инвертируется
  /// вместе с темой и остаётся контрастным.
  static InputDecorationTheme inputDecoration(
    AppThemeExtension t,
    TextTheme text,
  ) {
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.component),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      isDense: false,
      filled: true,
      fillColor: t.muted,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      hintStyle: text.bodyMedium?.copyWith(color: t.mutedForeground),
      labelStyle: text.bodyMedium?.copyWith(color: t.mutedForeground),
      errorStyle: text.bodySmall?.copyWith(color: t.destructive),
      border: border(t.input),
      enabledBorder: border(t.input),
      disabledBorder: border(t.border),
      focusedBorder: border(t.primary, width: AppDimens.borderEmphasis),
      errorBorder: border(t.destructive),
      focusedErrorBorder: border(t.destructive, width: AppDimens.borderEmphasis),
    );
  }

  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.component),
  );

  static FilledButtonThemeData filledButton() => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: _buttonShape,
      minimumSize: _buttonSize,
    ),
  );

  static OutlinedButtonThemeData outlinedButton() => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      shape: _buttonShape,
      minimumSize: _buttonSize,
    ),
  );

  static TextButtonThemeData textButton() => TextButtonThemeData(
    style: TextButton.styleFrom(
      shape: _buttonShape,
      minimumSize: _buttonSize,
    ),
  );

  static SegmentedButtonThemeData segmentedButton() => SegmentedButtonThemeData(
    style: ButtonStyle(shape: WidgetStatePropertyAll(_buttonShape)),
  );

  /// Чип (выбор недели): выбранный — заливка `primary` и текст `primary-foreground`,
  /// невыбранный — прозрачный с границей `border`. Для `ChoiceChip` выбранный цвет
  /// и стиль подписи берутся из `secondary*`, поэтому заданы и они.
  static ChipThemeData chip(AppThemeExtension t, TextTheme text) {
    final label = text.bodyMedium?.copyWith(color: t.foreground);

    return ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: t.primary,
      secondarySelectedColor: t.primary,
      disabledColor: t.muted,
      surfaceTintColor: Colors.transparent,
      side: BorderSide(color: t.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.component),
      ),
      showCheckmark: false,
      checkmarkColor: t.primaryForeground,
      labelStyle: label,
      secondaryLabelStyle: label?.copyWith(color: t.primaryForeground),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    );
  }

  static DialogThemeData dialog(AppThemeExtension t, TextTheme text) =>
      DialogThemeData(
        backgroundColor: t.popover,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.component),
          side: BorderSide(color: t.border),
        ),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium?.copyWith(color: t.popoverForeground),
      );

  static final _dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.component),
  );

  /// Системные диалоги Android: часы и календарь.
  static TimePickerThemeData timePicker(AppThemeExtension t) =>
      TimePickerThemeData(
        backgroundColor: t.popover,
        dialBackgroundColor: t.muted,
        hourMinuteShape: _dialogShape,
        dayPeriodShape: _dialogShape,
        shape: _dialogShape,
      );

  static DatePickerThemeData datePicker(AppThemeExtension t) =>
      DatePickerThemeData(
        backgroundColor: t.popover,
        surfaceTintColor: Colors.transparent,
        shape: _dialogShape,
      );

  static BottomSheetThemeData bottomSheet(AppThemeExtension t) =>
      BottomSheetThemeData(
        backgroundColor: t.popover,
        modalBackgroundColor: t.popover,
        showDragHandle: true,
        dragHandleColor: t.mutedForeground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.component),
          ),
          side: BorderSide(color: t.border),
        ),
      );

  static ProgressIndicatorThemeData progress(AppThemeExtension t) =>
      ProgressIndicatorThemeData(
        color: t.primary,
        linearTrackColor: t.muted,
        circularTrackColor: Colors.transparent,
      );
}
