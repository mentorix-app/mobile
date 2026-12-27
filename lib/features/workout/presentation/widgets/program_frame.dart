import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/large_title_frame.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Крупная шапка с кнопкой «назад» и словом «Программа» для экрана, пока
/// название программы ещё неизвестно или показывать его нечему: загрузка, ошибка,
/// «программа не назначена». Когда программа получена, на том же месте —
/// `LargeTitleSliverAppBar` с названием. [backFallback] — куда ведёт
/// «назад», если возвращаться некуда (экран открыт по прямой ссылке).
class ProgramFrame extends StatelessWidget {
  const ProgramFrame({
    super.key,
    required this.child,
    this.backFallback = RouteNames.trainers,
    this.title,
    this.showBack = true,
  });

  final Widget child;

  /// Заголовок шапки; по умолчанию «Программа».
  final String? title;
  final String backFallback;

  /// Кнопка «назад». Выключается у корня вкладки, куда возвращаться некуда.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: LargeTitleFrame(
          title: title ?? AppLocalizations.of(context).programTitle,
          leading: showBack
              ? AppBackButton(fallbackLocation: backFallback)
              : null,
          child: child,
        ),
      ),
    );
  }
}
