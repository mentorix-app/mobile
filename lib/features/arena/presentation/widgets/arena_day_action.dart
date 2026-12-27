import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Внести результат», а когда он уже внесён — «Изменить» (там же и удаление).
class ArenaDayAction extends StatelessWidget {
  const ArenaDayAction({super.key, required this.onPressed});

  /// Контекст кнопки: под `ArenaDayScope`, свой результат из него виден.
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocSelector<ArenaDayCubit, ArenaDayState, bool>(
      selector: (state) =>
          state is ArenaDayLoaded && state.leaderboard.myResult != null,
      builder: (context, submitted) => AppButton(
        label: submitted ? l10n.dayArenaEditAction : l10n.dayArenaSubmitAction,
        variant: submitted ? AppButtonVariant.neutral : AppButtonVariant.arena,
        onPressed: () => onPressed(context),
        height: AppButton.compactHeight,
      ),
    );
  }
}
