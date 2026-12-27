import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_bottom_bar_inset.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_platform.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_wheel_theme.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Время в настройках так, как его рисует платформа (`AppTimeRow` Addicted Gym):
/// слева подпись, справа время в плашке. iOS — тап раскрывает барабан под строкой,
/// ещё один сворачивает; Android — системный диалог с часами. Русский — 24 часа,
/// английский — AM/PM.
class AppTimeRow extends StatefulWidget {
  const AppTimeRow({
    super.key,
    required this.label,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  final String label;
  final int hour;
  final int minute;
  final void Function(int hour, int minute) onChanged;

  @override
  State<AppTimeRow> createState() => _AppTimeRowState();
}

class _AppTimeRowState extends State<AppTimeRow> {
  final _open = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  /// Барабан раскрылся ниже края экрана или под плавающей панелью вкладок —
  /// подвинуть его в видимую область.
  void _showWheel() {
    final row = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (row == null || position == null) return;
    final target = math.min(
      RenderAbstractViewport.of(row).getOffsetToReveal(row, 1).offset +
          AppBottomBarInset.of(context),
      position.maxScrollExtent,
    );
    if (target <= position.pixels) return;
    if (AppMotion.reduced(context)) {
      position.jumpTo(target);
      return;
    }
    position
        .animateTo(target, duration: AppMotion.medium, curve: AppMotion.settle)
        .ignore();
  }

  Future<void> _pickOnAndroid(bool uses24h) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: widget.hour, minute: widget.minute),
      // Формат — по языку приложения, как и везде, а не по настройке телефона.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: uses24h),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    widget.onChanged(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final locale = AppLocalizations.of(context).localeName;
    final uses24h = locale == 'ru';
    final time = DateTime(2000, 1, 1, widget.hour, widget.minute);
    final text = DateFormat(uses24h ? 'HH:mm' : 'h:mm a', locale).format(time);

    void tap() {
      HapticFeedback.selectionClick();
      if (AppPlatform.isCupertino(context)) {
        _open.value = !_open.value;
      } else {
        _pickOnAndroid(uses24h);
      }
    }

    return ValueListenableBuilder<bool>(
      valueListenable: _open,
      builder: (context, open, _) => AnimatedSize(
        duration: AppMotion.of(context, AppMotion.medium),
        curve: AppMotion.settle,
        alignment: Alignment.topCenter,
        onEnd: open ? _showWheel : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: AppPlatform.isCupertino(context) ? open : null,
              label: '${widget.label}, $text',
              excludeSemantics: true,
              onTap: tap,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: tap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimens.rowHeight,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(widget.label, style: textTheme.bodyLarge),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      AnimatedContainer(
                        duration: AppMotion.of(context, AppMotion.quick),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: open ? tokens.primary : tokens.muted,
                          borderRadius: BorderRadius.circular(
                            AppRadii.component,
                          ),
                        ),
                        child: Text(
                          text,
                          style: textTheme.titleMedium?.copyWith(
                            color: open
                                ? tokens.primaryForeground
                                : tokens.foreground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (open)
              SizedBox(
                height: AppDimens.wheelHeight,
                child: AppWheelTheme(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: uses24h,
                    initialDateTime: time,
                    // Напоминания перепланируются один раз, когда барабан
                    // остановился, а не на каждом делении.
                    changeReportingBehavior:
                        ChangeReportingBehavior.onScrollEnd,
                    onDateTimeChanged: (value) =>
                        widget.onChanged(value.hour, value.minute),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
