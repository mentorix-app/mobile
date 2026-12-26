import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_messaging.dart';

/// [PushMessaging] через канал `mentorix/push` (`ios/Runner/AppDelegate.swift`).
class ApnsPushMessaging implements PushMessaging {
  ApnsPushMessaging() {
    channel.setMethodCallHandler(_onCall);
  }

  static const channel = MethodChannel('mentorix/push');

  final _tokens = StreamController<ApnsToken>.broadcast();
  final _taps = StreamController<String>.broadcast();

  @override
  Stream<ApnsToken> get tokens => _tokens.stream;

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> attach() async {
    final route = await channel.invokeMethod<String>('attach');
    if (route != null) _taps.add(route);
  }

  @override
  Future<void> register() => channel.invokeMethod<void>('register');

  @override
  Future<void> unregister() => channel.invokeMethod<void>('unregister');

  @override
  Future<bool> canAskPermission() async =>
      await channel.invokeMethod<bool>('canAskPermission') ?? false;

  Future<void> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'token':
        _onToken(call.arguments);
      case 'tap':
        if (call.arguments case final String route) _taps.add(route);
      case 'registrationFailed':
        AppLogger.warning('APNs registration failed: ${call.arguments}');
    }
  }

  void _onToken(Object? arguments) {
    if (arguments case {'token': final String token, 'environment': final Object? raw}) {
      final environment = ApnsEnvironment.fromWire(raw);
      if (environment == null) {
        AppLogger.warning('APNs token without aps-environment is ignored');
        return;
      }
      DebugLog.write('mentorix.push', 'token received, ${environment.wire}');
      _tokens.add(ApnsToken(value: token, environment: environment));
    }
  }
}
