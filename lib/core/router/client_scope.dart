import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/core/activity/client_activity_on_resume.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_refresh_on_resume.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';

/// Общие данные клиента — над вкладками **и** над экранами, которые открываются
/// поверх них (программа, день, рейтинг, статистика, Health). Живёт, пока
/// открыт хотя бы один экран клиента; при выходе закрывается вместе с кубитами.
class ClientScope extends StatelessWidget {
  const ClientScope({
    super.key,
    required this.hasArena,
    required this.healthEnabled,
    required this.child,
  });

  /// Флаг `arena`: без вкладки нет и её кубита.
  final bool hasArena;

  /// Флаг `health`: читается при каждом возврате в приложение.
  final bool Function() healthEnabled;
  final Widget child;

  void _refreshShared(BuildContext context, int _) {
    context.read<TrainersCubit>().refresh(silent: true);
    if (hasArena) context.read<ArenaListCubit>().refresh(silent: true);
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => GetIt.I<ClientActivityCubit>()),
      // Список тренеров общий для «Тренировок», «Сегодня» и «Прогресса».
      BlocProvider(create: (_) => GetIt.I<TrainersCubit>()..load()),
      // Табло Арены: по нему рисуется и бейдж вкладки.
      if (hasArena)
        BlocProvider(create: (_) => GetIt.I<ArenaListCubit>()..load()),
      // Health: «Сегодня», «Прогресс» и профиль смотрят на одно состояние.
      BlocProvider(create: (_) => GetIt.I<HealthCubit>()),
      BlocProvider(create: (_) => GetIt.I<HealthSharingCubit>()),
    ],
    child: ClientActivityOnResume(
      child: HealthRefreshOnResume(
        enabled: healthEnabled,
        child: BlocListener<ClientActivityCubit, int>(
          listener: _refreshShared,
          child: child,
        ),
      ),
    ),
  );
}
