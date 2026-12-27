import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/auth/domain/entities/app_mode.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/push/domain/entities/push_target.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_messaging.dart';

/// Открывает экран по нажатию на push.
///
/// Сессия ещё восстанавливается — цель ждёт. Вышел из аккаунта, тренер,
/// администратор или онбординг не пройден — цель отбрасывается, приложение
/// остаётся на своём экране.
class PushNavigator {
  PushNavigator({
    required SessionCubit session,
    required OnboardingFlow flow,
    required PushMessaging messaging,
    required GoRouter Function() router,
    required void Function(BuildContext context, String completionId)
    openCompletion,
  }) : _session = session,
       _flow = flow,
       _messaging = messaging,
       _router = router,
       _openCompletion = openCompletion;

  final SessionCubit _session;
  final OnboardingFlow _flow;
  final PushMessaging _messaging;

  /// Лениво: роутер создаётся позже, вместе с флагами приложения.
  final GoRouter Function() _router;

  /// Лист дня поверх текущего экрана: открытый таймер или форма не теряются.
  final void Function(BuildContext context, String completionId)
  _openCompletion;

  late final StreamSubscription<String> _tapSubscription;
  late final StreamSubscription<SessionState> _sessionSubscription;
  PushTarget? _pending;

  void start() {
    _tapSubscription = _messaging.taps.listen(_onTap);
    _sessionSubscription = _session.stream.listen(_flush);
  }

  Future<void> dispose() async {
    await _tapSubscription.cancel();
    await _sessionSubscription.cancel();
  }

  void _onTap(String route) {
    final target = PushTarget.parse(route);
    if (target == null) {
      DebugLog.write('mentorix.push', 'unknown route ignored');
      return;
    }
    _pending = target;
    _flush(_session.state);
  }

  void _flush(SessionState state) {
    final target = _pending;
    if (target == null || state is SessionUnknown) return;
    _pending = null;
    if (!_canOpen(state)) return;

    unawaited(_open(target));
  }

  /// Экран по push ложится **поверх** текущего: открытый таймер или форма не
  /// теряются, «Назад» возвращает к ним.
  Future<void> _open(PushTarget target) async {
    await _pastSplash();
    if (!_canOpen(_session.state)) return;

    switch (target) {
      case PushProgramTarget(:final trainerId):
        _openDetail(RouteNames.trainerProgramPath(trainerId));
      case PushArenaTarget(:final leaderboardId):
        _openDetail(RouteNames.arenaLeaderboardPath(leaderboardId));
      case PushCompletionTarget(:final completionId):
        final context = _router().routerDelegate.navigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        _openCompletion(context, completionId);
    }
  }

  void _openDetail(String path) {
    final router = _router();
    // Арену могли выключить: тогда её маршрутов нет, остаёмся где были.
    if (router.configuration.findMatch(Uri.parse(path)).isError) return;

    // Открытый лист или диалог закрыл бы собой новый экран.
    router.routerDelegate.navigatorKey.currentState?.popUntil(
      (route) => route.settings is Page,
    );
    // Этот экран уже открыт сверху — заменяем его, чтобы данные перечитались.
    if (router.state.uri.path == path) {
      router.pushReplacement(path);
    } else {
      router.push(path);
    }
  }

  bool _canOpen(SessionState state) =>
      state is SessionAuthenticated &&
      state.mode == AppMode.client &&
      _flow.nextRoute(state.profile, hasTrainer: state.hasTrainer) ==
          RouteNames.home;

  /// Страница или лист поверх заставки исчезли бы вместе с ней: ждём, пока
  /// роутер с неё уйдёт.
  Future<void> _pastSplash() async {
    final delegate = _router().routerDelegate;
    if (_isPastSplash(delegate)) return;

    final ready = Completer<void>();
    void check() {
      if (_isPastSplash(delegate) && !ready.isCompleted) ready.complete();
    }

    delegate.addListener(check);
    await ready.future;
    delegate.removeListener(check);
    await WidgetsBinding.instance.endOfFrame;
  }

  static bool _isPastSplash(GoRouterDelegate delegate) {
    final configuration = delegate.currentConfiguration;
    if (configuration.isEmpty) return false;
    final path = configuration.uri.path;
    return path != RouteNames.splash && path != RouteNames.login;
  }
}
