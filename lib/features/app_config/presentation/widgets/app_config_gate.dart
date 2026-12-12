import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/config/store_config.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_state.dart';
import 'package:mentorix_app/features/app_update/presentation/screens/update_required_screen.dart';

/// Над роутером: пока версия ниже минимальной — только S-30, дальше пройти
/// нельзя. Заодно следит за возвратом в приложение и просит у кубита свежий
/// конфиг (кубит сам не чаще раза в 5 минут).
class AppConfigGate extends StatefulWidget {
  const AppConfigGate({super.key, required this.child});

  final Widget? child;

  @override
  State<AppConfigGate> createState() => _AppConfigGateState();
}

class _AppConfigGateState extends State<AppConfigGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<AppConfigCubit>().onResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIos = context.read<AppConfigCubit>().isIos;

    return BlocBuilder<AppConfigCubit, AppConfigState>(
      buildWhen: (a, b) => a.updateRequired != b.updateRequired,
      builder: (context, state) => state.updateRequired
          ? UpdateRequiredScreen(
              isIos: isIos,
              onUpdate: () {
                final url = isIos ? StoreConfig.iosUrl : StoreConfig.androidUrl;
                if (url.isEmpty) return;
                GetIt.I<ExternalLinkLauncher>().open(Uri.parse(url));
              },
            )
          : widget.child ?? const SizedBox.shrink(),
    );
  }
}
