import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';

/// Вернулись в приложение — табло Арены перечитывается тихо: по нему рисуется
/// бейдж вкладки (MOB-3.6).
class ArenaRefreshOnResume extends StatefulWidget {
  const ArenaRefreshOnResume({super.key, required this.child});

  final Widget child;

  @override
  State<ArenaRefreshOnResume> createState() => _ArenaRefreshOnResumeState();
}

class _ArenaRefreshOnResumeState extends State<ArenaRefreshOnResume>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ArenaListCubit>().refresh(silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
