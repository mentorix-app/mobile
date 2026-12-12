import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';

/// `stickers_enabled` из `GET /app/config` (F8). Без `AppConfigCubit` в дереве
/// (виджет-тесты, превью) стикеры включены.
bool stickersEnabled(BuildContext context) {
  try {
    return context.select<AppConfigCubit, bool>(
      (cubit) => cubit.state.config.stickersEnabled,
    );
  } on ProviderNotFoundException {
    return true;
  }
}
