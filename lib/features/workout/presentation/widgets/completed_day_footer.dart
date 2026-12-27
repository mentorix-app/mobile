import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/widgets/app_text_action.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Конец выполненного дня: переход к результатам тренировок. Сам статус
/// «Выполнено» — в карточке сверху (`CompletedDayCard`), второй раз не пишется.
class CompletedDayFooter extends StatelessWidget {
  const CompletedDayFooter({super.key, required this.trainerId});

  final String trainerId;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppTextAction(
        label: AppLocalizations.of(context).statsResults,
        onPressed: () => context.push(RouteNames.progressStatsPath(trainerId)),
      ),
    );
  }
}
