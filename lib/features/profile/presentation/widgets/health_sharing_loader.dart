import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';

/// Перечитывает доступы тренеров при открытии экрана: `HealthSharingCubit` один
/// на оболочку, на него смотрят S-26, S-28 и «Прогресс → Здоровье».
class HealthSharingLoader extends StatefulWidget {
  const HealthSharingLoader({super.key, required this.child});

  final Widget child;

  @override
  State<HealthSharingLoader> createState() => _HealthSharingLoaderState();
}

class _HealthSharingLoaderState extends State<HealthSharingLoader> {
  @override
  void initState() {
    super.initState();
    context.read<HealthSharingCubit>().load();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
