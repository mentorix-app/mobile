import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';

/// Приложение открыли или вернулись в него — Health перечитывается и
/// синхронизируется (R-5.2). [enabled] — флаг Health на этот момент.
class HealthRefreshOnResume extends StatefulWidget {
  const HealthRefreshOnResume({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool Function() enabled;
  final Widget child;

  @override
  State<HealthRefreshOnResume> createState() => _HealthRefreshOnResumeState();
}

class _HealthRefreshOnResumeState extends State<HealthRefreshOnResume>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) _refresh();
  }

  void _refresh() {
    if (widget.enabled()) context.read<HealthCubit>().refresh(ifStale: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
