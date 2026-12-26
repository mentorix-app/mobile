import 'dart:async';

import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_messaging.dart';

const testApnsToken = ApnsToken(
  value: '00112233445566778899aabbccddeeff',
  environment: ApnsEnvironment.sandbox,
);

/// Как iOS: на каждый `register` приходит текущий [token].
class FakePushMessaging implements PushMessaging {
  final _tokens = StreamController<ApnsToken>.broadcast();
  final _taps = StreamController<String>.broadcast();

  ApnsToken token = testApnsToken;
  bool canAsk = false;
  int registerCalls = 0;
  int unregisterCalls = 0;

  void changeToken(ApnsToken value) => _tokens.add(token = value);

  void tap(String route) => _taps.add(route);

  @override
  Stream<ApnsToken> get tokens => _tokens.stream;

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> attach() async {}

  @override
  Future<void> register() async {
    registerCalls++;
    _tokens.add(token);
  }

  @override
  Future<void> unregister() async => unregisterCalls++;

  @override
  Future<bool> canAskPermission() async => canAsk;
}
