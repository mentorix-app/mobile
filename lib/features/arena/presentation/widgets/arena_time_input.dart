import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_platform.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_fields.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_wheel.dart';

/// Время комплекса (S-17) так, как его вводят на платформе: барабан на iOS, поля
/// «мм : сс» с цифровой клавиатурой на Android.
class ArenaTimeInput extends StatelessWidget {
  const ArenaTimeInput({
    super.key,
    required this.timeSec,
    required this.maxMinutes,
  });

  final ValueNotifier<int> timeSec;
  final int maxMinutes;

  @override
  Widget build(BuildContext context) => AppPlatform.isCupertino(context)
      ? ArenaTimeWheel(timeSec: timeSec, maxMinutes: maxMinutes)
      : ArenaTimeFields(timeSec: timeSec, maxMinutes: maxMinutes);
}
