import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_sheet_frame.dart';
import 'package:mentorix_app/core/widgets/app_sheet_header.dart';
import 'package:mentorix_app/core/widgets/app_wheel_theme.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Барабан даты iOS в листе (`AppDatePicker`). «Готово» возвращает дату,
/// закрытие листа — `null`.
class AppDateWheelSheet extends StatefulWidget {
  const AppDateWheelSheet({
    super.key,
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<AppDateWheelSheet> createState() => _AppDateWheelSheetState();
}

class _AppDateWheelSheetState extends State<AppDateWheelSheet> {
  late final _date = ValueNotifier<DateTime>(widget.initialDate);

  @override
  void dispose() {
    _date.dispose();
    super.dispose();
  }

  void _confirm() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(_date.value);
  }

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    header: AppSheetHeader(title: widget.title),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppDimens.wheelSheetHeight,
          child: AppWheelTheme(
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: widget.initialDate,
              minimumDate: widget.firstDate,
              maximumDate: widget.lastDate,
              onDateTimeChanged: (value) => _date.value = value,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: AppLocalizations.of(context).doneAction,
          variant: AppButtonVariant.primary,
          height: AppDimens.buttonHeightMd,
          onPressed: _confirm,
        ),
      ],
    ),
  );
}
