import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/push/data/apns_push_messaging.dart';
import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Future<void> fromNative(String method, Object? arguments) =>
      messenger.handlePlatformMessage(
        ApnsPushMessaging.channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );

  tearDown(
    () => messenger.setMockMethodCallHandler(ApnsPushMessaging.channel, null),
  );

  test('токен со средой; без известной среды — пропускается', () async {
    final messaging = ApnsPushMessaging();
    final tokens = <ApnsToken>[];
    messaging.tokens.listen(tokens.add);

    await fromNative('token', {'token': 'aa', 'environment': 'production'});
    await fromNative('token', {'token': 'bb', 'environment': ''});
    await fromNative('token', null);
    await pumpEventQueue();

    expect(tokens, [
      const ApnsToken(value: 'aa', environment: ApnsEnvironment.production),
    ]);
  });

  test('нажатие до запуска приходит из attach, следующие — из канала', () async {
    messenger.setMockMethodCallHandler(
      ApnsPushMessaging.channel,
      (call) async => call.method == 'attach' ? '/first' : null,
    );
    final messaging = ApnsPushMessaging();
    final taps = <String>[];
    messaging.taps.listen(taps.add);

    await messaging.attach();
    await fromNative('tap', '/second');
    await pumpEventQueue();

    expect(taps, ['/first', '/second']);
  });
}
