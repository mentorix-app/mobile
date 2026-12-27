import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';

/// Вернулись в приложение — данные могли измениться без него: день отметили в
/// Telegram-боте, тренер ответил или поменял программу.
class ClientActivityOnResume extends StatefulWidget {
  const ClientActivityOnResume({super.key, required this.child});

  final Widget child;

  @override
  State<ClientActivityOnResume> createState() => _ClientActivityOnResumeState();
}

class _ClientActivityOnResumeState extends State<ClientActivityOnResume>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ClientActivityCubit>().touch();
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
