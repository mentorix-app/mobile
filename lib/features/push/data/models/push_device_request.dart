import 'package:mentorix_app/features/push/domain/entities/push_device.dart';

/// Тело `PUT /client/push-devices/{installation_id}`.
class PushDeviceRequest {
  const PushDeviceRequest(this.device);

  final PushDevice device;

  Map<String, Object?> toJson() => {
    'platform': 'ios',
    'apns_environment': device.token.environment.wire,
    'push_token': device.token.value,
    if (device.appVersion.isNotEmpty) 'app_version': device.appVersion,
    'locale': device.languageCode,
  };
}
